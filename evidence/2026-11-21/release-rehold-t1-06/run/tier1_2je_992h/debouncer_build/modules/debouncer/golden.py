def init():
    return {"clean": 0, "count": 0}


def step(state, inputs):
    clean = state["clean"]
    count = state["count"]
    noisy = inputs.get("noisy", 0) & 1
    rst = inputs.get("rst", 0) & 1

    if rst:
        clean = 0
        count = 0
    elif noisy == clean:
        count = 0
    elif count == 7:
        clean = noisy
        count = 0
    else:
        count += 1

    # Example 1 requires the new value on call eight.
    # Pre-edge sampling would first expose it on call nine.
    return {"clean": clean, "count": count}, {"clean": clean}