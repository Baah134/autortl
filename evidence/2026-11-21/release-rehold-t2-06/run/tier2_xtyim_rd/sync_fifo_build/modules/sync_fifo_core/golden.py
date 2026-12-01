def init():
    return dict()

def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        return init(), {"out_data": 0}

    out_data = inputs.get("in_data", 0) & 0xFF
    return state, {"out_data": out_data}