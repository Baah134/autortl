CLKS_PER_BIT = 16


def init():
    return dict(active=0, phase=0, bit_index=0, payload=0, tx=1)


def step(state, inputs):
    last_phase = CLKS_PER_BIT - 1
    active = state["active"]
    phase = state["phase"]
    bit_index = state["bit_index"]
    payload = state["payload"]
    tx = state["tx"]

    if inputs.get("rst", 0) & 1:
        active = 0
        phase = 0
        bit_index = 0
        payload = 0
        tx = 1
    elif not active or (bit_index == 9 and phase == last_phase):
        phase = 0
        bit_index = 0
        if inputs.get("tx_valid", 0) & 1:
            active = 1
            payload = inputs.get("tx_data", 0) & 255
            tx = 0
        else:
            active = 0
            tx = 1
    elif phase == last_phase:
        phase = 0
        bit_index = bit_index + 1
        if bit_index == 9:
            tx = 1
        else:
            tx = payload & 1
            payload = payload >> 1
    else:
        phase = phase + 1

    state = dict(
        active=active, phase=phase, bit_index=bit_index, payload=payload, tx=tx
    )
    tx_ready = int(not active or (bit_index == 9 and phase == last_phase))
    return state, dict(tx_ready=tx_ready, tx=tx)