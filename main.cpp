#include <cmath>
#include <iostream>
#include <limits>
#include <numbers>
#include <stdexcept>

namespace {

#if defined(__cpp_lib_math_constants) && __cpp_lib_math_constants >= 201907L
constexpr double kPi = std::numbers::pi;
#else
constexpr double kPi = 3.14159265358979323846;
#endif


double calcA(double x, double y) {
    const double denom = x + (x * x) / 4.0;
    if (std::abs(denom) < 1e-12) {
        throw std::domain_error("Деление на ноль в знаменателе (x + x^2 / 4 = 0).");
    }

    const double factor1 = y - std::sqrt(std::abs(x));
    const double factor2 = x - (y / denom);
    const double arg = std::abs(factor1 * factor2);

    if (arg <= 0.0) {
        throw std::domain_error("Аргумент натурального логарифма должен быть положительным.");
    }

    return std::log(arg);
}


double calcB(double x, double y) {
    const double denom = 18.0 * y - 1.0;
    if (std::abs(denom) < 1e-12) {
        throw std::domain_error("Деление на ноль в знаменателе (18y - 1 = 0).");
    }

    const double numerator = (y * y) + 12.0 * x * y - 3.0 * (x * x);
    return std::exp(x) - (numerator / denom);
}


double calcC(double x, double y) {
    if (std::abs(x) < 1e-12) {
        throw std::domain_error("Деление на ноль в слагаемом 6 / x (x = 0).");
    }

    const double denom = std::sin(y) - x * kPi;
    if (std::abs(denom) < 1e-12) {
        throw std::domain_error("Деление на ноль в знаменателе (sin(y) - x*pi = 0).");
    }

    return (kPi + std::cos(x * y)) / denom + (6.0 / x);
}


double readDouble(const char* prompt) {
    double value{};
    while (true) {
        std::cout << prompt;
        if (std::cin >> value && std::isfinite(value)) {
            return value;
        }
        std::cout << "Ошибка ввода. Введите корректное число.\n";
        std::cin.clear();
        std::cin.ignore(std::numeric_limits<std::streamsize>::max(), '\n');
    }
}

} 

int main() {
 
    const auto circleArea = [](double r) -> double {
        if (r < 0.0) {
            throw std::domain_error("Радиус круга не может быть отрицательным.");
        }
        return kPi * r * r;
    };

    while (true) {
        std::cout << "\n=== Меню вычислений ===\n"
                  << "1. Вычислить a\n"
                  << "2. Вычислить b\n"
                  << "3. Вычислить c\n"
                  << "4. Вычислить площадь круга S = pi * R^2\n"
                  << "0. Выход\n"
                  << "Выберите пункт: ";

        int choice{};
        if (!(std::cin >> choice)) {
            std::cout << "Некорректный выбор.\n";
            std::cin.clear();
            std::cin.ignore(std::numeric_limits<std::streamsize>::max(), '\n');
            continue;
        }

        if (choice == 0) {
            break;
        }

        try {
            switch (choice) {
                case 1: {
                    const double x = readDouble("Введите x: ");
                    const double y = readDouble("Введите y: ");
                    std::cout << "a = " << calcA(x, y) << '\n';
                    break;
                }
                case 2: {
                    const double x = readDouble("Введите x: ");
                    const double y = readDouble("Введите y: ");
                    std::cout << "b = " << calcB(x, y) << '\n';
                    break;
                }
                case 3: {
                    const double x = readDouble("Введите x: ");
                    const double y = readDouble("Введите y: ");
                    std::cout << "c = " << calcC(x, y) << '\n';
                    break;
                }
                case 4: {
                    const double r = readDouble("Введите радиус R: ");
                    std::cout << "S = " << circleArea(r) << '\n';
                    break;
                }
                default:
                    std::cout << "Нет такого пункта меню.\n";
                    break;
            }
        } catch (const std::exception& ex) {
            std::cout << "Ошибка вычисления: " << ex.what() << '\n';
        }
    }

    return 0;
}
