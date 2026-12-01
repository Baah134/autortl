def init():
    return dict()


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        return init(), {"out_data": 0}

    return state, {"out_data": int(inputs.get("in_data", 0)) & 255}