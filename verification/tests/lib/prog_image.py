"""Program images for the behavioral store, verification/models/prog_sram.v."""

WORDS = 512  # 16-bit instructions in 1 KB


def load(store, instructions):
    """Write 512 instructions into the store, two to each 32-bit word, the even address low."""
    assert len(instructions) == WORDS
    for row in range(WORDS // 2):
        low, high = instructions[2 * row : 2 * row + 2]
        store.mem[row].value = high << 16 | low
