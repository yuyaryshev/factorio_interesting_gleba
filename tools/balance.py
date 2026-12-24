"""Gross steady-state MW per occupied planting plot, Space Age 2.1.28.
One isolated 40 MW reactor. No neighbour bonus, capital costs or downtime.
"""
for bonus in (0, .1):
    centrifuge = 1 + 2 * bonus
    assembler = 1 + 4 * bonus
    chamber = 1.5 + 4 * bonus
    jelly = 50 * 4 * chamber * 1 * 2.5 / 300
    # Per cell craft: one U235, 19 U238. Reprocess all 10*assembler cells.
    # Kovarex uses three net U238 per centrifuge U235 yield. Natural U235
    # offsets that cost, so one ore processing batch contributes the following
    # amount of U238 equivalent.
    equivalent = centrifuge * (.993 + .007 * 3 / centrifuge)
    cost = 19 + 3 / centrifuge - 10 * assembler * 3 / 5 * centrifuge
    ore_per_hour = (40 * 3600 / 8000) / (10 * assembler) * cost * 10 / equivalent
    uranium = 50 * 12 * .001 * 25
    nuclear = 40 * uranium / ore_per_hour
    wood = 60 * 2 * 2.5 / 300
    coal = 50 * .6 * 2 * 4 * 2.5 / 300
    print(f'Bonus per module {bonus:.0%}: {ore_per_hour:.2f} ore/h; '
          f'{40/nuclear:.2f} mineral vs {40/jelly:.2f} jelly trees for 40 MW')
    print(f'Per plot {nuclear:.3f} MW reactor + {wood:.3f} wood + {coal:.3f} coal '
          f'vs {jelly:.3f} MW jelly. Ratio uranium {nuclear/jelly:.3f}, '
          f'all fuels {(nuclear+wood+coal)/jelly:.3f}')
