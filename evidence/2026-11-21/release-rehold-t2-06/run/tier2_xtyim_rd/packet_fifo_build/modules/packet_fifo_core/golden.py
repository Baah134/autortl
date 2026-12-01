def init():
    return dict()


def step(state, inputs):
    if int(inputs.get("rst", 0)) & 1:
        return init(), {"out_data": 0, "out_last": 0}

    outputs = {
        "out_data": int(inputs.get("in_data", 0)) & 0xFF,
        "out_last": int(inputs.get("in_last", 0)) & 1,
    }
    return state, outputs