def calculate_average(numbers: list[int | float]) -> float:
    if not numbers:
        raise ValueError("Нельзя вычислить среднее пустого списка.")
    return sum(numbers) / len(numbers)


def find_max(numbers: list[int | float]) -> int | float:
    return max(numbers)


def count_positive(numbers: list[int | float]) -> int:
    return sum(1 for number in numbers if number > 0)


def analyze_numbers(
    numbers: list[int | float],
) -> tuple[int | float, int | float, float]:
    average = calculate_average(numbers)
    return min(numbers), find_max(numbers), average
