
import numpy as np

# ATH50KR8B3950K0.5% specifications
R25 = 50_000       # Ohms
T25 = 25 + 273.15  # Kelvin
B = 3950           # Kelvin

R25_tol = 0.005    # ±0.5%
B_tol = 0.01       # ±1%

def thermistor_temperature(R, R_measurement_tol=0.0):

    R = np.asarray(R, dtype=float)

    # if np.any(R <= 0):
    #     raise ValueError("Resistance must be positive.")

    # Nominal temperature
    T = 1 / (1/T25 + np.log(R/R25)/B)
    T_C = T - 273.15

    # Evaluate all tolerance combinations
    temperatures = []

    for r25_factor in [1-R25_tol, 1+R25_tol]:
        for b_factor in [1-B_tol, 1+B_tol]:
            for r_factor in [
                1-R_measurement_tol,
                1+R_measurement_tol
            ]:
                r_actual = R * r_factor
                r25_actual = R25 * r25_factor
                b_actual = B * b_factor

                temp = 1 / (
                    1/T25 +
                    np.log(r_actual/r25_actual)/b_actual
                )

                temperatures.append(temp - 273.15)

    temperatures = np.array(temperatures)

    T_min = np.min(temperatures, axis=0)
    T_max = np.max(temperatures, axis=0)

    error_minus = T_C - T_min
    error_plus = T_max - T_C

    return T_C, error_minus, error_plus

# 

#Example: Convert a single resistance reading
# R_read = 3260  # Ohms

# T, T_err_minus, T_err_plus = thermistor_temperature(
    # R_read,
    # R_measurement_tol=0.0
# )

# print(f"Temperature: {float(T):.2f} °C")
# print(f"Uncertainty: -{float(T_err_minus):.2f} / "
    #   f"+{float(T_err_plus):.2f} °C")


#Example: Convert an array of resistance readings
# resistance_values = np.array([50000, 40000, 30000, 20000])

# temps, err_minus, err_plus = thermistor_temperature(
    # resistance_values
# )

# for r, t, em, ep in zip(
    # resistance_values, temps, err_minus, err_plus
# ):
    # print(f"{r:.0f} Ohms: {t:.2f} "
        #   f"(-{em:.2f}/+{ep:.2f}) °C")
