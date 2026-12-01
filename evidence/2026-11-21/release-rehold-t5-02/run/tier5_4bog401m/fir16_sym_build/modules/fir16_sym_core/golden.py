def init():
    coefficients = (-6, -20, -24, 18, 110, 226, 330, 390)
    return dict(coefficients=coefficients + coefficients[::-1], history=[0] * 15)


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state["history"] = [0] * 15
        return state, dict(out_sample=0)

    sample = inputs.get("in_sample", 0) & 0xFFFF
    if sample & 0x8000:
        sample -= 0x10000

    samples = [sample] + state["history"]
    acc = 0
    for coefficient, tap_sample in zip(state["coefficients"], samples):
        acc += coefficient * tap_sample

    rounded = (acc + 1024) >> 11
    saturated = max(-32768, min(32767, rounded))
    samples.pop()
    state["history"] = samples
    return state, dict(out_sample=saturated & 0xFFFF)