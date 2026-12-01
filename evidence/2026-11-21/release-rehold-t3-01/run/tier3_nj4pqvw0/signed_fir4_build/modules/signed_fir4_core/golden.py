def init():
    return dict(x1=0, x2=0, x3=0)


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        return init(), dict(out_data=0)

    x = inputs.get("x", 0) & 255
    if x >= 128:
        x = x - 256

    x1 = state["x1"]
    x2 = state["x2"]
    x3 = state["x3"]
    result = 3 * x - 5 * x1 + 7 * x2 - 2 * x3

    state["x1"] = x
    state["x2"] = x1
    state["x3"] = x2
    return state, dict(out_data=result & 8191)