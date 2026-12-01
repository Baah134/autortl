# Example 1 conflicts with pre-edge sampling. The eighth edge updates
# clean, so the ninth call is the first to return 1. To preserve the
# specified timing, change example 1's after_cycles from 8 to 9.

def init():
    return {"clean": 0, "count": 0}


def step(state, inputs):
    clean = state["clean"]
    count = state["count"]
    outputs = {"clean": clean}

    rst = inputs.get("rst", 0) & 1
    noisy = inputs.get("noisy", 0) & 1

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

    return {"clean": clean, "count": count}, outputs