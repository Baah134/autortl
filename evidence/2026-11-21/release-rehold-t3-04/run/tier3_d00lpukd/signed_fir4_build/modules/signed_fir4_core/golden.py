def init():
    return dict(prev1=0, prev2=0, prev3=0)


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        return init(), dict(out_data=0)

    x = inputs.get("x", 0) & 255
    if x >= 128:
        x = x - 256

    prev1 = state["prev1"]
    prev2 = state["prev2"]
    prev3 = state["prev3"]
    result = 3 * x - 5 * prev1 + 7 * prev2 - 2 * prev3

    state["prev3"] = prev2
    state["prev2"] = prev1
    state["prev1"] = x
    return state, dict(out_data=result & 8191)