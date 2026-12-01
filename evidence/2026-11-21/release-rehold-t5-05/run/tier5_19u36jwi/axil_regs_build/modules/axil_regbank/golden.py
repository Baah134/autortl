def init():
    return {"registers": [0, 0, 0x00000100, 0, 0, 0, 0x52544C35, 0]}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state = init()
        registers = state["registers"]
    else:
        registers = state["registers"].copy()
        clear = 0

        if inputs.get("wr_en", 0) & 1:
            index = inputs.get("wr_idx", 0) & 7
            data = inputs.get("wr_data", 0) & 0xFFFFFFFF
            strobes = inputs.get("wr_strb", 0) & 0xF
            registers[7] = (registers[7] + 1) & 0xFFFFFFFF

            if index < 3:
                byte_mask = 0
                for lane in range(4):
                    if strobes & (1 << lane):
                        byte_mask |= 0xFF << (8 * lane)
                registers[index] = (registers[index] & ~byte_mask) | (data & byte_mask)
            elif strobes & 1:
                if index == 3:
                    registers[3] = data & 0xFF
                elif index == 4:
                    clear = data & 0xFF

        registers[4] = (registers[4] & ~clear) | (inputs.get("irq_set", 0) & 0xFF)
        registers[5] = inputs.get("status_in", 0) & 0xFFFFFFFF
        state = {"registers": registers}

    regs_flat = 0
    for index in range(8):
        regs_flat |= registers[index] << (32 * index)

    outputs = {
        "regs_flat": regs_flat,
        "ctrl": registers[0],
        "irq": int((registers[4] & registers[3]) != 0),
    }
    return state, outputs