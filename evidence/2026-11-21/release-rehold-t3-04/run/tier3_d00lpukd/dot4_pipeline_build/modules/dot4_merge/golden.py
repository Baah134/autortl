def init():
    return {"dot_result": 0}

def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        result = 0
    else:
        left_sum = inputs.get("left_sum", 0) & 0x1FFFF
        right_sum = inputs.get("right_sum", 0) & 0x1FFFF
        result = (left_sum + right_sum) & 0x3FFFF

    state["dot_result"] = result
    outputs = {"dot_result": result}
    return state, outputs