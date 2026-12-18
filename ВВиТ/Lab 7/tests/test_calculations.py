import pytest

from calculations import analyze_numbers, calculate_average, count_positive, find_max


def test_average_positive():
    assert calculate_average([10, 20, 30]) == 20


def test_average_fraction():
    assert calculate_average([-2, 3]) == pytest.approx(0.5)


def test_average_empty():
    with pytest.raises(ValueError):
        calculate_average([])


def test_find_max_negative():
    assert find_max([-10, -5, -20]) == -5


def test_find_max_single_value():
    assert find_max([7]) == 7


def test_find_max_empty():
    with pytest.raises(ValueError):
        find_max([])


def test_count_positive_excludes_zero():
    assert count_positive([-1, 0, 1]) == 1


def test_count_positive_with_duplicates():
    assert count_positive([2, 2, -1, 3]) == 3


def test_count_positive_empty():
    assert count_positive([]) == 0


def test_analyze_positive():
    assert analyze_numbers([4, 2, 6]) == (2, 6, 4)


def test_analyze_negative():
    assert analyze_numbers([-9, -3, -6]) == (-9, -3, -6)


def test_analyze_mixed():
    assert analyze_numbers([-3, 0, 9]) == (-3, 9, 2)


def test_analyze_single_value():
    assert analyze_numbers([7]) == (7, 7, 7)


def test_analyze_fraction():
    assert analyze_numbers([1.5, 1.5, 2]) == pytest.approx((1.5, 2, 5 / 3))


def test_analyze_empty():
    with pytest.raises(ValueError):
        analyze_numbers([])
