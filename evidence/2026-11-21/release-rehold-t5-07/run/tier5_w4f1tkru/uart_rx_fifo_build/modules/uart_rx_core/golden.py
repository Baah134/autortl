def init():
    return {
        "OVERSAMPLE_DIV": 2,
        "sync1": 1,
        "sync2": 1,
        "state": "IDLE",
        "offset": 0,
        "votes": 0,
        "received": 0,
        "rx_data": 0,
        "rx_strobe": 0,
        "frame_err": 0,
    }


def step(state, inputs):
    divisor = inputs.get("OVERSAMPLE_DIV", state["OVERSAMPLE_DIV"])
    if inputs.get("rst", 0) & 1:
        state = init()
        state["OVERSAMPLE_DIV"] = divisor
    else:
        state["OVERSAMPLE_DIV"] = divisor
        line = state["sync2"]
        state["sync2"] = state["sync1"]
        state["sync1"] = inputs.get("rx", 1) & 1
        state["rx_strobe"] = 0
        state["frame_err"] = 0

        if state["state"] == "IDLE":
            if line == 0:
                state["state"] = "BUSY"
                state["offset"] = 0
                state["votes"] = 0
                state["received"] = 0
        elif state["state"] == "WAIT_IDLE":
            if line == 1:
                state["state"] = "IDLE"
        else:
            offset = state["offset"] + 1
            state["offset"] = offset
            bit_period = 16 * divisor
            phase = offset % bit_period

            if phase == 7 * divisor:
                state["votes"] = line
            elif phase == 8 * divisor:
                state["votes"] += line
            elif phase == 9 * divisor:
                state["votes"] += line
                bit_value = int(state["votes"] >= 2)
                bit_index = offset // bit_period

                if bit_index == 0:
                    if bit_value == 1:
                        state["state"] = "IDLE"
                elif bit_index == 9:
                    if bit_value == 1:
                        state["rx_data"] = state["received"]
                        state["rx_strobe"] = 1
                        state["state"] = "IDLE"
                    else:
                        state["frame_err"] = 1
                        state["state"] = "WAIT_IDLE"
                else:
                    state["received"] |= bit_value << (bit_index - 1)

    outputs = {
        "rx_data": state["rx_data"],
        "rx_strobe": state["rx_strobe"],
        "frame_err": state["frame_err"],
    }
    return state, outputs