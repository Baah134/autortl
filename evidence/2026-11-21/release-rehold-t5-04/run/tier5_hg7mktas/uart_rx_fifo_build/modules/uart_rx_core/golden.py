OVERSAMPLE_DIV = 2


def init():
    return dict(
        OVERSAMPLE_DIV=OVERSAMPLE_DIV,
        sync1=1,
        sync2=1,
        mode="IDLE",
        offset=0,
        votes=0,
        received=0,
        rx_data=0,
        rx_strobe=0,
        frame_err=0,
    )


def step(state, inputs):
    state["rx_strobe"] = 0
    state["frame_err"] = 0

    if inputs.get("rst", 0) & 1:
        state["sync1"] = 1
        state["sync2"] = 1
        state["mode"] = "IDLE"
        state["offset"] = 0
        state["votes"] = 0
        state["received"] = 0
        state["rx_data"] = 0
    else:
        line = state["sync2"]
        state["sync2"] = state["sync1"]
        state["sync1"] = inputs.get("rx", 1) & 1

        if state["mode"] == "IDLE":
            if line == 0:
                state["mode"] = "BUSY"
                state["offset"] = 0
                state["votes"] = 0
                state["received"] = 0
        elif state["mode"] == "WAIT_IDLE":
            if line == 1:
                state["mode"] = "IDLE"
        else:
            divisor = state["OVERSAMPLE_DIV"]
            bit_cycles = 16 * divisor
            offset = state["offset"] + 1
            state["offset"] = offset
            phase = offset % bit_cycles

            if phase == 7 * divisor:
                state["votes"] = line
            elif phase == 8 * divisor:
                state["votes"] += line
            elif phase == 9 * divisor:
                state["votes"] += line
                bit_value = int(state["votes"] >= 2)
                bit_index = offset // bit_cycles

                if bit_index == 0:
                    if bit_value == 1:
                        state["mode"] = "IDLE"
                elif bit_index < 9:
                    state["received"] |= bit_value << (bit_index - 1)
                elif bit_value == 1:
                    state["mode"] = "IDLE"
                    state["rx_data"] = state["received"]
                    state["rx_strobe"] = 1
                else:
                    state["mode"] = "WAIT_IDLE"
                    state["frame_err"] = 1

    outputs = dict(
        rx_data=state["rx_data"] & 255,
        rx_strobe=state["rx_strobe"],
        frame_err=state["frame_err"],
    )
    return state, outputs