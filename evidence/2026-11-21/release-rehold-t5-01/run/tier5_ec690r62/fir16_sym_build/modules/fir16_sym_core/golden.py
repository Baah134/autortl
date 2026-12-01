def init():
    coefficients = (-6, -20, -24, 18, 110, 226, 330, 390)
    return dict(coefficients=coefficients, history=[0] * 15)

def step(state, inputs):
    if inputs.get("rst", 0):
        state["history"] = [0] * 15
        return state, dict(out_sample=0)

    sample = inputs.get("in_sample", 0) & 0xFFFF
    if sample & 0x8000:
        sample = sample - 0x10000

    history = state["history"]
    coefficients = state["coefficients"]
    acc = coefficients[0] * (sample + history[14])
    for k in range(1, 8):
        acc = acc + coefficients[k] * (history[k - 1] + history[14 - k])

    rounded = (acc + 1024) >> 11
    saturated = min(32767, max(-32768, rounded))
    state["history"] = [sample] + history[:14]

    return state, dict(out_sample=saturated & 0xFFFF)