CLKS_PER_BIT = 16


def init():
    return dict(shift=0, position=10, elapsed=0, tx=1)


def step(state, inputs):
    shift = state["shift"]
    position = state["position"]
    elapsed = state["elapsed"]
    tx = state["tx"]
    last_cycle = CLKS_PER_BIT - 1
    ready = position == 10 or (position == 9 and elapsed == last_cycle)

    if inputs.get("rst", 0) & 1:
        shift = 0
        position = 10
        elapsed = 0
        tx = 1
    elif ready and (inputs.get("tx_valid", 0) & 1):
        shift = inputs.get("tx_data", 0) & 255
        position = 0
        elapsed = 0
        tx = 0
    elif position != 10:
        if elapsed == last_cycle:
            elapsed = 0
            position += 1
            if position <= 8:
                tx = shift & 1
                shift >>= 1
            else:
                tx = 1
        else:
            elapsed += 1

    state = dict(shift=shift, position=position, elapsed=elapsed, tx=tx)
    ready = position == 10 or (position == 9 and elapsed == last_cycle)
    outputs = dict(tx_ready=int(ready), tx=tx)
    return state, outputs