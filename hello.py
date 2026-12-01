"""A simple script that greets and does basic math checks."""


def greet(name: str = "World") -> str:
    return f"Hello, {name}!"


def add(a: int, b: int) -> int:
    return a + b


def main() -> None:
    print(greet("OpenCode"))

    result = add(2, 3)
    print(f"2 + 3 = {result}")

    assert result == 5, "add() is broken"
    assert greet() == "Hello, World!", "greet() default is broken"
    print("All checks passed.")


if __name__ == "__main__":
    main()
