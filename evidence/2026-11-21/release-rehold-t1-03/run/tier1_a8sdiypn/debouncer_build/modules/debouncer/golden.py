def init():
    return dict(clean=0, count=0)


def step(state, inputs):
    clean = state["clean"]
    count = state["count"]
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

    # Example 1 requires returning the post-edge value on call eight.
    # The stated latency-zero pre-edge rule would first return it on call nine.
    return dict(clean=clean, count=count), dict(clean=clean)