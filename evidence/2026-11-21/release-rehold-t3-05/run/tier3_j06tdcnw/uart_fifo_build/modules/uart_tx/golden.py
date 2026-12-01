CLKS_PER_BIT = 16


def init():
    return dict(
        period_reload=CLKS_PER_BIT - 1,
        position=10,
        countdown=0,
        payload=0,
        tx=1,
    )


def step(state, inputs):
    position = state["position"]
    countdown = state["countdown"]
    payload = state["payload"]
    tx = state["tx"]
    period_reload = state["period_reload"]
    ready = position == 10 or (position == 9 and countdown == 0)

    if inputs.get("rst", 0) & 1:
        position = 10
        countdown = 0
        payload = 0
        tx = 1
    elif ready:
        if inputs.get("tx_valid", 0) & 1:
            position = 0
            countdown = period_reload
            payload = inputs.get("tx_data", 0) & 255
            tx = 0
        else:
            position = 10
            tx = 1
    elif countdown != 0:
        countdown -= 1
    else:
        position += 1
        countdown = period_reload
        if position == 9:
            tx = 1
        else:
            tx = payload & 1
            payload >>= 1

    state["position"] = position
    state["countdown"] = countdown
    state["payload"] = payload
    state["tx"] = tx
    outputs = dict(
        tx_ready=int(position == 10 or (position == 9 and countdown == 0)),
        tx=tx,
    )
    return state, outputs