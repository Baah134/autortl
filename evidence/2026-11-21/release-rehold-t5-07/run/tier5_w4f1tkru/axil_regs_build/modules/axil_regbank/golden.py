def init():
    return {"regs": [0, 0, 0x00000100, 0, 0, 0, 0x52544C35, 0]}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state = init()
        regs = state["regs"]
    else:
        regs = state["regs"].copy()
        regs[5] = inputs.get("status_in", 0) & 0xFFFFFFFF
        clear = 0

        if inputs.get("wr_en", 0) & 1:
            regs[7] = (regs[7] + 1) & 0xFFFFFFFF
            index = inputs.get("wr_idx", 0) & 7
            data = inputs.get("wr_data", 0) & 0xFFFFFFFF
            strobes = inputs.get("wr_strb", 0) & 15

            if index < 3:
                lane_mask = 0
                for lane in range(4):
                    if strobes & (1 << lane):
                        lane_mask = lane_mask | (0xFF << (8 * lane))
                regs[index] = (regs[index] & ~lane_mask) | (data & lane_mask)
            elif strobes & 1:
                if index == 3:
                    regs[3] = data & 0xFF
                elif index == 4:
                    clear = data & 0xFF

        regs[4] = (regs[4] & ~clear) | (inputs.get("irq_set", 0) & 0xFF)
        state = {"regs": regs}

    regs_flat = 0
    for index in range(8):
        regs_flat = regs_flat | (regs[index] << (32 * index))

    outputs = {
        "regs_flat": regs_flat,
        "ctrl": regs[0],
        "irq": int((regs[4] & regs[3]) != 0),
    }
    return state, outputs