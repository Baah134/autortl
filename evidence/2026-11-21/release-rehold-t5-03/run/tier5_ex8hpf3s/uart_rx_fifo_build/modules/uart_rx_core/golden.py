def init():
    return {
        "OVERSAMPLE_DIV": 2,
        "sync1": 1,
        "sync2": 1,
        "mode": "IDLE",
        "frame_offset": 0,
        "votes": 0,
        "received_bits": 0,
        "rx_data": 0,
        "rx_strobe": 0,
        "frame_err": 0,
    }


def step(state, inputs):
    divider = inputs.get("OVERSAMPLE_DIV", state["OVERSAMPLE_DIV"])

    if inputs.get("rst", 0) & 1:
        state = init()
    else:
        line = state["sync2"]
        state["sync2"] = state["sync1"]
        state["sync1"] = inputs.get("rx", 1) & 1
        state["rx_strobe"] = 0
        state["frame_err"] = 0

        if state["mode"] == "IDLE":
            if line == 0:
                state["mode"] = "BUSY"
                state["frame_offset"] = 0
                state["votes"] = 0
                state["received_bits"] = 0
        elif state["mode"] == "WAIT_IDLE":
            if line == 1:
                state["mode"] = "IDLE"
        else:
            offset = state["frame_offset"] + 1
            state["frame_offset"] = offset
            bit_cycles = 16 * divider
            phase = offset % bit_cycles

            if phase == 7 * divider:
                state["votes"] = line
            elif phase == 8 * divider:
                state["votes"] += line
            elif phase == 9 * divider:
                state["votes"] += line
                bit_value = int(state["votes"] >= 2)
                bit_index = offset // bit_cycles

                if bit_index == 0:
                    if bit_value == 1:
                        state["mode"] = "IDLE"
                elif bit_index < 9:
                    state["received_bits"] |= bit_value << (bit_index - 1)
                elif bit_value == 1:
                    state["mode"] = "IDLE"
                    state["rx_data"] = state["received_bits"]
                    state["rx_strobe"] = 1
                else:
                    state["mode"] = "WAIT_IDLE"
                    state["frame_err"] = 1

    state["OVERSAMPLE_DIV"] = divider
    outputs = {
        "rx_data": state["rx_data"],
        "rx_strobe": state["rx_strobe"],
        "frame_err": state["frame_err"],
    }
    return state, outputs