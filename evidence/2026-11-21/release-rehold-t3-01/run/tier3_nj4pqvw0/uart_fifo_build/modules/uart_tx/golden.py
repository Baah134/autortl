def init():
    clks_per_bit = 16
    return {
        "clks_per_bit": clks_per_bit,
        "cycle": 10 * clks_per_bit,
        "data": 0,
    }


def step(state, inputs):
    clks_per_bit = state["clks_per_bit"]
    idle_cycle = 10 * clks_per_bit
    last_cycle = idle_cycle - 1
    cycle = state["cycle"]
    data = state["data"]

    if inputs.get("rst", 0) & 1:
        cycle = idle_cycle
        data = 0
    elif cycle >= last_cycle:
        if inputs.get("tx_valid", 0) & 1:
            cycle = 0
            data = inputs.get("tx_data", 0) & 255
        else:
            cycle = idle_cycle
    else:
        cycle = cycle + 1

    bit_index = cycle // clks_per_bit
    if bit_index == 0:
        tx = 0
    elif bit_index < 9:
        tx = (data >> (bit_index - 1)) & 1
    else:
        tx = 1

    state["cycle"] = cycle
    state["data"] = data
    return state, {"tx_ready": int(cycle >= last_cycle), "tx": tx}