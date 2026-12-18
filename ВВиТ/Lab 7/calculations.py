"""Вычисления над списками чисел."""


def calculate_average(numbers: list[int | float]) -> float:
    """Возвращает среднее арифметическое непустого списка."""
    if not numbers:
        raise ValueError("Нельзя вычислить среднее пустого списка.")
    return sum(numbers) / len(numbers)


def find_max(numbers: list[int | float]) -> int | float:
    """Возвращает наибольшее число непустого списка."""
    return max(numbers)


def count_positive(numbers: list[int | float]) -> int:
    """Считает элементы, строго большие нуля."""
    return sum(1 for number in numbers if number > 0)


def analyze_numbers(
    numbers: list[int | float],
) -> tuple[int | float, int | float, float]:
    """Возвращает минимум, максимум и среднее арифметическое."""
    average = calculate_average(numbers)
    return min(numbers), find_max(numbers), average
