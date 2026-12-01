def init():
    return dict(CLKS_PER_BIT=16, phase=10, period=0, shift=0, tx=1)


def step(state, inputs):
    last_period = state["CLKS_PER_BIT"] - 1
    phase = state["phase"]
    period = state["period"]
    shift = state["shift"]
    tx = state["tx"]
    ready = phase == 10 or (phase == 9 and period == last_period)

    if inputs.get("rst", 0) & 1:
        phase = 10
        period = 0
        shift = 0
        tx = 1
    elif ready:
        period = 0
        if inputs.get("tx_valid", 0) & 1:
            phase = 0
            shift = inputs.get("tx_data", 0) & 255
            tx = 0
        else:
            phase = 10
            tx = 1
    elif period == last_period:
        period = 0
        phase += 1
        if phase == 9:
            tx = 1
        else:
            tx = shift & 1
            shift >>= 1
    else:
        period += 1

    state["phase"] = phase
    state["period"] = period
    state["shift"] = shift
    state["tx"] = tx
    outputs = dict(
        tx_ready=int(phase == 10 or (phase == 9 and period == last_period)),
        tx=tx,
    )
    return state, outputs