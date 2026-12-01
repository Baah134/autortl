def init():
    half = (-6, -20, -24, 18, 110, 226, 330, 390)
    coefficients = list(half)
    for index in range(7, -1, -1):
        coefficients.append(half[index])
    return {"coefficients": coefficients, "history": [0] * 15}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state["history"] = [0] * 15
        return state, {"out_sample": 0}

    sample = inputs.get("in_sample", 0) & 0xFFFF
    if sample & 0x8000:
        sample -= 0x10000

    coefficients = state["coefficients"]
    history = state["history"]
    acc = coefficients[0] * sample
    for index in range(15):
        acc += coefficients[index + 1] * history[index]

    rounded = (acc + 1024) >> 11
    saturated = max(-32768, min(32767, rounded))

    for index in range(14, 0, -1):
        history[index] = history[index - 1]
    history[0] = sample

    return state, {"out_sample": saturated & 0xFFFF}