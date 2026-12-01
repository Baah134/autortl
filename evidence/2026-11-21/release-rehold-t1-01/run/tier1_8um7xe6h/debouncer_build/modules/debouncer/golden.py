def init():
    return {"clean": 0, "count": 0}


def step(state, inputs):
    clean = state["clean"]
    count = state["count"]
    noisy = inputs.get("noisy", 0) & 1

    if inputs.get("rst", 0) & 1:
        clean = 0
        count = 0
    elif noisy == clean:
        count = 0
    elif count == 7:
        clean = noisy
        count = 0
    else:
        count += 1

    # Example 1 requires post-edge observation on call eight, which conflicts
    # with the stated pre-edge observation rule.
    return {"clean": clean, "count": count}, {"clean": clean}