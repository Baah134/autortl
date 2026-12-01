def init():
    return dict(
        OVERSAMPLE_DIV=2,
        sync1=1,
        sync2=1,
        mode=0,
        offset=0,
        vote_count=0,
        received=0,
        rx_data=0,
        rx_strobe=0,
        frame_err=0,
    )


def step(state, inputs):
    divisor = inputs.get("OVERSAMPLE_DIV", state["OVERSAMPLE_DIV"])
    if inputs.get("rst", 0) & 1:
        state = init()
    else:
        line = state["sync2"]
        state["sync2"] = state["sync1"]
        state["sync1"] = inputs.get("rx", 1) & 1
        state["rx_strobe"] = 0
        state["frame_err"] = 0

        mode = state["mode"]
        if mode == 0:  # IDLE
            if line == 0:
                state["mode"] = 1
                state["offset"] = 0
                state["vote_count"] = 0
                state["received"] = 0
        elif mode == 1:  # BUSY
            offset = state["offset"] + 1
            state["offset"] = offset
            bit_cycles = 16 * divisor
            phase = offset % bit_cycles

            if phase == 7 * divisor:
                state["vote_count"] = line
            elif phase == 8 * divisor:
                state["vote_count"] += line
            elif phase == 9 * divisor:
                state["vote_count"] += line
                bit_value = int(state["vote_count"] >= 2)
                bit_index = offset // bit_cycles

                if bit_index == 0:
                    if bit_value == 1:
                        state["mode"] = 0
                elif bit_index < 9:
                    state["received"] |= bit_value << (bit_index - 1)
                elif bit_value == 1:
                    state["rx_data"] = state["received"] & 255
                    state["rx_strobe"] = 1
                    state["mode"] = 0
                else:
                    state["frame_err"] = 1
                    state["mode"] = 2
        elif line == 1:  # WAIT_IDLE
            state["mode"] = 0

    state["OVERSAMPLE_DIV"] = divisor
    outputs = dict(
        rx_data=state["rx_data"],
        rx_strobe=state["rx_strobe"],
        frame_err=state["frame_err"],
    )
    return state, outputs