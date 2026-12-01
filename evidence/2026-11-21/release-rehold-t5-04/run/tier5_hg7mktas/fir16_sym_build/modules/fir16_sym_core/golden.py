def init():
    half = (-6, -20, -24, 18, 110, 226, 330, 390)
    coefficients = list(half)
    for k in range(7, -1, -1):
        coefficients.append(half[k])
    return dict(coefficients=coefficients, history=[0] * 15)


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state["history"] = [0] * 15
        return state, dict(out_sample=0)

    sample = inputs.get("in_sample", 0) & 0xFFFF
    if sample & 0x8000:
        sample -= 0x10000

    history = state["history"]
    coefficients = state["coefficients"]
    acc = coefficients[0] * sample
    for k in range(1, 16):
        acc += coefficients[k] * history[k - 1]

    rounded = (acc + 1024) >> 11
    saturated = max(-32768, min(32767, rounded))
    state["history"] = [sample] + history[:14]
    return state, dict(out_sample=saturated & 0xFFFF)