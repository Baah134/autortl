def init():
    return {
        "coefficients": (-6, -20, -24, 18, 110, 226, 330, 390),
        "history": [0] * 15,
    }


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state["history"] = [0] * 15
        return state, {"out_sample": 0}

    sample = inputs.get("in_sample", 0) & 65535
    if sample & 32768:
        sample = sample - 65536

    samples = [sample] + state["history"]
    acc = 0
    for k, coefficient in enumerate(state["coefficients"]):
        acc = acc + coefficient * (samples[k] + samples[15 - k])

    rounded = (acc + 1024) >> 11
    saturated = max(-32768, min(32767, rounded))
    state["history"] = samples[:15]
    return state, {"out_sample": saturated & 65535}