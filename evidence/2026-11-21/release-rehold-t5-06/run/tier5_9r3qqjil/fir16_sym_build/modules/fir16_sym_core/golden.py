def init():
    half = (-6, -20, -24, 18, 110, 226, 330, 390)
    coefficients = list(half)
    for index in range(7, -1, -1):
        coefficients.append(half[index])
    return dict(coefficients=coefficients, history=[0] * 15)


def step(state, inputs):
    coefficients = state["coefficients"]
    if inputs.get("rst", 0) & 1:
        return dict(coefficients=coefficients, history=[0] * 15), dict(out_sample=0)

    sample = inputs.get("in_sample", 0) & 0xFFFF
    if sample & 0x8000:
        sample -= 0x10000

    history = [sample] + state["history"]
    acc = 0
    for coefficient, tap_sample in zip(coefficients, history):
        acc += coefficient * tap_sample
    history.pop()

    rounded = (acc + 1024) >> 11
    saturated = min(32767, max(-32768, rounded))
    return dict(coefficients=coefficients, history=history), dict(out_sample=saturated & 0xFFFF)