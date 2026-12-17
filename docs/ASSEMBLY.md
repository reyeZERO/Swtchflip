# Assembly (Rev A.1)

> Work ESD-safe and disconnect the battery before touching any flex. Fit the modchip and test it **before** the console goes into the new shell.

## Before you start
1. **Bench test:**
   - Joy-Cons on the rail, without cells.
   - The modchip boots (Hekate/RCM).
   - Check for shorts on the battery and USB-C rails.
2. **V2 (Mariko) boards:** use the **V2 CPU flex** for the Picofly/HWFLY install.
3. **V2 fans:** the 2017 and 2019 replacement fans differ. Check your fan's ears against the bosses (measurement M16).

## Steps
1. **Inserts:** fit all 29 heat-set inserts (see [PRINTING.md](PRINTING.md)).
2. **Magnets:** glue the 4 magnets and mark the polarity so the lid and deck attract.
3. **Deck Top, face down:**
   - D-pad and button caps, then the membranes
   - Joy-Con carriers and stick cradles, then the stick modules
   - shoulder and trigger levers
4. **Rail-dock clamps:** console rail boards ↔ Joy-Con rail boards.
5. **Mainboard:** lay it Side-A down onto the Deck Top bosses. Fit the heatsink and fan, then screw in from Side-B (the original screw path).
6. **Deck Bottom, on the bench:**
   - battery flat in its bay, with foam and a strap
   - speakers into their floor pockets
   - game-card/jack module onto its shelf pads, then reconnect its flex
   - power/volume flex to the left-wall button caps
7. **Modchip:**
   - Wires go in the channels and Kapton goes over the chip.
   - The chip must stay inside the marked keep-out, which has 2.4 mm of relief.
8. **Lid:**
   - Glass into the bezel with 0.15 mm display tape.
   - LCD in.
   - Close the Lid Back over it with 6 × M2 screws.
9. **Hinge:**
   - Route the FPCs through the knuckle cradles with 1.25 turns around the rotors.
   - Fit both friction hinges.
   - Cycle the lid 0→160° twenty times **before** connecting the FPCs.
10. **Close the deck:**
    - Pins A/E align the halves.
    - Drive 7 × M2 × 16 screws from below and stick on the feet.
11. **Functional test:**
    - touch
    - sticks and buttons
    - Joy-Con attach
    - fan airflow
    - game card, jack and speakers
    - charging over USB-C

Screw positions and more detail are in [`DESIGN.md` §8](../DESIGN.md#8-assembly-sequence).
