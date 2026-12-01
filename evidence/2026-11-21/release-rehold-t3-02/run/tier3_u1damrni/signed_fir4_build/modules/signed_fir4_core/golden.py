def init():
    return {"previous1": 0, "previous2": 0, "previous3": 0}


def step(state, inputs):
    if inputs.get("rst", 0):
        return init(), {"out_data": 0}

    x = inputs.get("x", 0) & 255
    if x >= 128:
        x = x - 256

    previous1 = state["previous1"]
    previous2 = state["previous2"]
    previous3 = state["previous3"]
    result = 3 * x - 5 * previous1 + 7 * previous2 - 2 * previous3

    state["previous3"] = previous2
    state["previous2"] = previous1
    state["previous1"] = x

    return state, {"out_data": result & 8191}