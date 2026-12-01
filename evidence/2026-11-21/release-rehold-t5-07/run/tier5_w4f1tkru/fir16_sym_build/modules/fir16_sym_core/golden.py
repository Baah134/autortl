def init():
    return {
        "coefficients": (-6, -20, -24, 18, 110, 226, 330, 390),
        "history": [0] * 15,
    }


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state["history"] = [0] * 15
        return state, {"out_sample": 0}

    sample = inputs.get("in_sample", 0) & 0xFFFF
    if sample & 0x8000:
        sample = sample - 0x10000

    coefficients = state["coefficients"]
    history = state["history"]
    acc = coefficients[0] * (sample + history[14])
    for k in range(1, 8):
        acc = acc + coefficients[k] * (history[k - 1] + history[14 - k])

    rounded = (acc + 1024) >> 11
    saturated = max(-32768, min(32767, rounded))
    state["history"] = [sample] + history[:14]
    return state, {"out_sample": saturated & 0xFFFF}