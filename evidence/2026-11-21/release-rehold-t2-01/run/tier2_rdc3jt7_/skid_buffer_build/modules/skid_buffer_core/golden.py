def init():
    return dict()


def step(state, inputs):
    out_data = 0
    if inputs.get("rst", 0) & 1 == 0:
        out_data = inputs["in_data"] & 255
    return state, {"out_data": out_data}