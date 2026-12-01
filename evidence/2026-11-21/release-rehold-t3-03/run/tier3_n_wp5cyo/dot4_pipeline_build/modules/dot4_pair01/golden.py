def init():
    return {"pair01_sum": 0}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        pair01_sum = 0
    else:
        a0 = inputs.get("a0", 0) & 0xFF
        b0 = inputs.get("b0", 0) & 0xFF
        a1 = inputs.get("a1", 0) & 0xFF
        b1 = inputs.get("b1", 0) & 0xFF
        pair01_sum = (a0 * b0 + a1 * b1) & 0x1FFFF

    state["pair01_sum"] = pair01_sum
    outputs = {"pair01_sum": pair01_sum}
    return state, outputs