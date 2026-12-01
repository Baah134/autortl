def init():
    return {"pair23_sum": 0}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        pair23_sum = 0
    else:
        a2 = inputs.get("a2", 0) & 0xFF
        b2 = inputs.get("b2", 0) & 0xFF
        a3 = inputs.get("a3", 0) & 0xFF
        b3 = inputs.get("b3", 0) & 0xFF
        pair23_sum = (a2 * b2 + a3 * b3) & 0x1FFFF

    state["pair23_sum"] = pair23_sum
    outputs = {"pair23_sum": pair23_sum}
    return state, outputs