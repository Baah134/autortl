def init():
    return dict()


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        return init(), {"out_data": 0}

    a0 = inputs.get("a0", 0) & 0xFF
    b0 = inputs.get("b0", 0) & 0xFF
    a1 = inputs.get("a1", 0) & 0xFF
    b1 = inputs.get("b1", 0) & 0xFF
    a2 = inputs.get("a2", 0) & 0xFF
    b2 = inputs.get("b2", 0) & 0xFF
    a3 = inputs.get("a3", 0) & 0xFF
    b3 = inputs.get("b3", 0) & 0xFF

    partial01 = a0 * b0 + a1 * b1
    partial23 = a2 * b2 + a3 * b3
    return state, {"out_data": (partial01 + partial23) & 0x3FFFF}