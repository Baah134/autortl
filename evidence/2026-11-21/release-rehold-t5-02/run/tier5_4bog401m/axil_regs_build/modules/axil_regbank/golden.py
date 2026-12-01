def init():
    return {"regs": [0, 0, 0x00000100, 0, 0, 0, 0x52544C35, 0]}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state = init()
        regs = state["regs"]
    else:
        regs = state["regs"].copy()
        clear = 0
        regs[5] = inputs.get("status_in", 0) & 0xFFFFFFFF

        if inputs.get("wr_en", 0) & 1:
            idx = inputs.get("wr_idx", 0) & 7
            data = inputs.get("wr_data", 0) & 0xFFFFFFFF
            strb = inputs.get("wr_strb", 0) & 15
            regs[7] = (regs[7] + 1) & 0xFFFFFFFF

            if idx < 3:
                write_mask = 0
                for lane in range(4):
                    if strb & (1 << lane):
                        write_mask |= 0xFF << (8 * lane)
                regs[idx] = (regs[idx] & ~write_mask) | (data & write_mask)
            elif strb & 1:
                if idx == 3:
                    regs[3] = data & 0xFF
                elif idx == 4:
                    clear = data & 0xFF

        irq_set = inputs.get("irq_set", 0) & 0xFF
        regs[4] = (regs[4] & ~clear) | irq_set
        state = {"regs": regs}

    regs_flat = 0
    for idx, value in enumerate(regs):
        regs_flat |= value << (32 * idx)

    outputs = {
        "regs_flat": regs_flat,
        "ctrl": regs[0],
        "irq": int((regs[4] & regs[3]) != 0),
    }
    return state, outputs