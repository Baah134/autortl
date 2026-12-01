def init():
    return dict()


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        return init(), {"out_data": 0}

    product0 = (inputs.get("a0", 0) & 255) * (inputs.get("b0", 0) & 255)
    product1 = (inputs.get("a1", 0) & 255) * (inputs.get("b1", 0) & 255)
    product2 = (inputs.get("a2", 0) & 255) * (inputs.get("b2", 0) & 255)
    product3 = (inputs.get("a3", 0) & 255) * (inputs.get("b3", 0) & 255)
    out_data = (product0 + product1 + product2 + product3) & 0x3FFFF
    return state, {"out_data": out_data}