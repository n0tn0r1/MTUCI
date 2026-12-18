"""Демонстрация вычислений и проверок assert."""

from calculations import analyze_numbers, calculate_average, count_positive, find_max


def main() -> None:
    average = calculate_average([10, 20, 30])
    maximum = find_max([-10, -5, -20])
    positive_count = count_positive([-1, 0, 1])

    assert average == 20, f"Ожидалось среднее 20, получено {average}"
    assert maximum == -5, f"Ожидался максимум -5, получено {maximum}"
    assert positive_count == 1, (
        f"Ожидалось одно положительное число, получено {positive_count}"
    )

    print(f"Среднее [10, 20, 30]: {average:g}")
    print(f"Максимум [-10, -5, -20]: {maximum}")
    print(f"Положительных чисел в [-1, 0, 1]: {positive_count}")

    minimum, maximum, average = analyze_numbers([-3, 0, 9])
    print(
        f"Анализ [-3, 0, 9]: минимум {minimum}, максимум {maximum}, среднее {average:g}"
    )
    print("Все проверки assert выполнены.")


if __name__ == "__main__":
    main()
