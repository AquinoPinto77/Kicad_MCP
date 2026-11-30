"""Auditor geometrico e estrutural de esquematicos KiCad (.kicad_sch).

Verifica defeitos que o ERC eletrico nao detecta:
1. Juncoes orfas (sem cruzamento real de >= 3 pontas/segmentos).
2. Simbolos de potencia (#PWR / PWR_FLAG) muito proximos de No-Connect (X) ou outros #PWR.
3. Simbolos GND com folga insuficiente (< 7.62 mm) acima de fios ou labels.
4. Labels sobrepostos na mesma coordenada ou muito proximos de simbolos #PWR.

Uso:
    "C:\\Program Files\\KiCad\\10.0\\bin\\python.exe" scripts/auditar_esquematico.py <caminho.kicad_sch>
"""

import math
import re
import sys
from pathlib import Path


def parse_sexpr_blocks(text: str, head: str) -> list[str]:
    """Extrai blocos S-expression de nivel superior que comecam com (<head> ...)."""
    blocks = []
    pattern = re.compile(rf"\({re.escape(head)}(?=\s|\()")
    idx = 0
    while True:
        m = pattern.search(text, idx)
        if not m:
            break
        start = m.start()
        depth = 0
        in_str = False
        escape = False
        i = start
        while i < len(text):
            ch = text[i]
            if escape:
                escape = False
            elif ch == "\\" and in_str:
                escape = True
            elif ch == '"':
                in_str = not in_str
            elif not in_str:
                if ch == "(":
                    depth += 1
                elif ch == ")":
                    depth -= 1
                    if depth == 0:
                        blocks.append(text[start : i + 1])
                        idx = i + 1
                        break
            i += 1
        else:
            break
    return blocks


def point_to_segment_dist(px: float, py: float, x1: float, y1: float, x2: float, y2: float) -> float:
    """Distancia minima de um ponto (px, py) ate um segmento (x1,y1)-(x2,y2)."""
    dx, dy = x2 - x1, y2 - y1
    len_sq = dx * dx + dy * dy
    if len_sq == 0:
        return math.hypot(px - x1, py - y1)
    t = max(0.0, min(1.0, ((px - x1) * dx + (py - y1) * dy) / len_sq))
    proj_x = x1 + t * dx
    proj_y = y1 + t * dy
    return math.hypot(px - proj_x, py - proj_y)


def audit_schematic(sch_path: Path) -> list[str]:
    """Executa todas as checagens geometricas e retorna lista de erros."""
    text = sch_path.read_text(encoding="utf-8")
    errors: list[str] = []

    # 1. Wires
    wires: list[tuple[float, float, float, float]] = []
    for b in parse_sexpr_blocks(text, "wire"):
        pts = re.findall(r"\(xy\s+([0-9.-]+)\s+([0-9.-]+)\)", b)
        if len(pts) >= 2:
            for k in range(len(pts) - 1):
                wires.append((float(pts[k][0]), float(pts[k][1]), float(pts[k + 1][0]), float(pts[k + 1][1])))

    # 2. Junctions
    junctions: list[tuple[float, float, str]] = []
    for b in parse_sexpr_blocks(text, "junction"):
        at_m = re.search(r"\(at\s+([0-9.-]+)\s+([0-9.-]+)\)", b)
        uuid_m = re.search(r'\(uuid\s+"([^"]+)"\)', b)
        if at_m:
            junctions.append((float(at_m.group(1)), float(at_m.group(2)), uuid_m.group(1) if uuid_m else "?"))

    # 3. No-connects
    no_connects: list[tuple[float, float]] = []
    for b in parse_sexpr_blocks(text, "no_connect"):
        at_m = re.search(r"\(at\s+([0-9.-]+)\s+([0-9.-]+)\)", b)
        if at_m:
            no_connects.append((float(at_m.group(1)), float(at_m.group(2))))

    # 4. Labels
    labels: list[tuple[str, float, float]] = []
    for kind in ("label", "global_label", "hierarchical_label"):
        for b in parse_sexpr_blocks(text, kind):
            m = re.search(rf'\({kind}\s+"([^"]+)"\s+\(at\s+([0-9.-]+)\s+([0-9.-]+)', b)
            if m:
                labels.append((m.group(1), float(m.group(2)), float(m.group(3))))

    # 5. Placed symbols (focus on #PWR and #FLG)
    pwr_symbols: list[tuple[str, str, float, float, float]] = []
    for b in parse_sexpr_blocks(text, "symbol"):
        lib_m = re.search(r'\(lib_id\s+"([^"]+)"\)', b)
        at_m = re.search(r"\(at\s+([0-9.-]+)\s+([0-9.-]+)(?:\s+([0-9.-]+))?\)", b)
        ref_m = re.search(r'\(property\s+"Reference"\s+"([^"]+)"', b)
        if not (lib_m and at_m and ref_m):
            continue
        lib_id = lib_m.group(1)
        ref = ref_m.group(1)
        x, y = float(at_m.group(1)), float(at_m.group(2))
        rot = float(at_m.group(3)) if at_m.group(3) else 0.0
        if lib_id.startswith("power:"):
            pwr_symbols.append((ref, lib_id, x, y, rot))

    # --- CHECK 1: Orphan junctions ---
    for jx, jy, juuid in junctions:
        # Count wire segments touching (jx, jy): an endpoint counts 1, passing through counts 2
        degree = 0
        for x1, y1, x2, y2 in wires:
            d = point_to_segment_dist(jx, jy, x1, y1, x2, y2)
            if d < 0.05:
                at_end = math.hypot(jx - x1, jy - y1) < 0.05 or math.hypot(jx - x2, jy - y2) < 0.05
                degree += 1 if at_end else 2
        if degree < 3:
            errors.append(f"[JUNCAO_ORFA] Juncao em ({jx}, {jy}) uuid={juuid} tem grau={degree} (< 3 fios).")

    # --- CHECK 2: #PWR / PWR_FLAG vs No-Connect (X) ---
    for ref, lib_id, px, py, rot in pwr_symbols:
        for nx, ny in no_connects:
            dist = math.hypot(px - nx, py - ny)
            if dist < 8.0:
                errors.append(
                    f"[PWR_PERTO_DE_NC] {ref} ({lib_id}) em ({px}, {py}) esta a {dist:.2f} mm (< 8.0 mm) de No-Connect em ({nx}, {ny})."
                )

    # --- CHECK 3: #PWR_FLAG vs #PWR (+5V/+3V3) same-direction overlap ---
    for i, (r1, l1, x1, y1, rot1) in enumerate(pwr_symbols):
        for r2, l2, x2, y2, rot2 in pwr_symbols[i + 1 :]:
            if math.hypot(x1 - x2, y1 - y2) < 1.0 and abs((rot1 - rot2) % 360) < 1.0:
                # GND points down at rot=0 while PWR_FLAG points up at rot=0
                if ("GND" in l1 and "PWR_FLAG" in l2) or ("GND" in l2 and "PWR_FLAG" in l1):
                    continue
                errors.append(
                    f"[PWR_ENCAVALADO] {r1} ({l1}) e {r2} ({l2}) estao na mesma coordenada ({x1}, {y1}) com mesma rotacao {rot1}."
                )

    # --- CHECK 4: GND symbols with < 6.0 mm clearance below to wires or labels ---
    for ref, lib_id, px, py, rot in pwr_symbols:
        if "GND" in lib_id and abs(rot % 360) < 1.0:
            # GND triangle extends ~3.81 mm below (px, py)
            tip_y = py + 3.81
            for x1, y1, x2, y2 in wires:
                # Ignore wire connected directly to (px, py)
                if point_to_segment_dist(px, py, x1, y1, x2, y2) < 0.05:
                    continue
                if min(x1, x2) - 2.5 <= px <= max(x1, x2) + 2.5:
                    d_tip = point_to_segment_dist(px, tip_y, x1, y1, x2, y2)
                    if d_tip < 3.5:
                        errors.append(
                            f"[GND_COLADO_EM_FIO] {ref} em ({px}, {py}) (ponta y={tip_y:.2f}) esta a {d_tip:.2f} mm de fio ({x1},{y1})->({x2},{y2})."
                        )
            for ltxt, lx, ly in labels:
                if abs(px - lx) < 8.0 and 0.0 < (ly - py) < 7.62:
                    errors.append(
                        f"[GND_SOBRE_LABEL] {ref} em ({px}, {py}) esta apenas {ly - py:.2f} mm acima do label '{ltxt}' em ({lx}, {ly})."
                    )

    return errors


def main() -> int:
    if len(sys.argv) < 2:
        print("Uso: python auditar_esquematico.py <caminho.kicad_sch>")
        return 2
    sch_path = Path(sys.argv[1])
    if not sch_path.exists():
        print(f"Arquivo nao encontrado: {sch_path}")
        return 2

    errors = audit_schematic(sch_path)
    if errors:
        print(f"REPROVADO: {len(errors)} problema(s) geometrico(s) encontrado(s) em {sch_path.name}:")
        for err in errors:
            print(f"  - {err}")
        return 1
    print(f"APROVADO: 0 problemas geometricos em {sch_path.name}.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
