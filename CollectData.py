# ********************************************************************
#
#  $Id: helloworld.py 58233 2023-12-04 10:57:58Z seb $
#
#  An example that shows how to use a  Yocto-MaxiThermistor
#
#  You can find more information on our web site:
#   Yocto-MaxiThermistor documentation:
#      https://www.yoctopuce.com/EN/products/yocto-maxithermistor/doc.html
#   Python API Reference:
#      https://www.yoctopuce.com/EN/doc/reference/yoctolib-python-EN.html
#
# *********************************************************************

#!/usr/bin/python
# -*- coding: utf-8 -*- 
import os, sys
# add ../../Sources to the PYTHONPATH
sys.path.append(os.path.join("..", "..", "Sources"))

from yocto_api import *
from yocto_temperature import *

import time
from datetime import datetime
import csv

from resistanceToTemp import *

start_time = time.perf_counter()

def get_uptime():
    return time.perf_counter() - start_time

headers = ["Thermistor 1","Thermistor 1 Error", "Thermistor 2", "Thermistor 2 Error", "Thermistor 3", "Thermistor 3 Error", "Thermistor 4", "Thermistor 4 Error","Thermistor 5", "Thermistor 5 Error", "Time (s)"]
rows = []
steadyStateArray = []

def usage():
    scriptname = os.path.basename(sys.argv[0])
    print("Usage:")
    print(scriptname + ' <serial_number>')
    print(scriptname + ' <logical_name>')
    print(scriptname + ' any  ')
    sys.exit()


def die(msg):
    sys.exit(msg + ' (check USB cable)')

SteadyArray = []
def detect_steadyState(value):
    SteadyArray.append(value)
    if len(SteadyArray) > 10:
        SteadyArray.pop(0)

    if len(SteadyArray) < 10:
        return False

    max_val = max(SteadyArray)
    min_val = min(SteadyArray)

    if (max_val - min_val) < 0.05:
        return True
    else:
        return False

errmsg = YRefParam()

if len(sys.argv) < 2:
    usage()

target = sys.argv[1]

# Setup the API to use local USB devices
if YAPI.RegisterHub("usb", errmsg) != YAPI.SUCCESS:
    sys.exit("init error" + errmsg.value)

if target == 'any':
    # retreive any temperature sensor
    sensor = YTemperature.FirstTemperature()
    if sensor is None:
        die('No module connected')
else:
    sensor = YTemperature.FindTemperature(target + '.temperature1')

if not (sensor.isOnline()):
    die('device not connected')

# retreive module serial
serial = sensor.get_module().get_serialNumber()

# retreive all 5 channels
channel1 = YTemperature.FindTemperature(serial + '.temperature1')
channel2 = YTemperature.FindTemperature(serial + '.temperature2')
channel3 = YTemperature.FindTemperature(serial + '.temperature3')
channel4 = YTemperature.FindTemperature(serial + '.temperature4')
channel5 = YTemperature.FindTemperature(serial + '.temperature6')


samplingFreq = "1" #per second

channel1.set_logFrequency(samplingFreq + "/s")
channel2.set_logFrequency(samplingFreq + "/s")
channel3.set_logFrequency(samplingFreq + "/s")
channel4.set_logFrequency(samplingFreq + "/s")
channel5.set_logFrequency(samplingFreq + "/s")



showResistance = False

Thermistor1CorrectionFactor = 0

timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")

os.makedirs("TestValues", exist_ok=True)

filelive = open(f"TestValues/liveVals_{timestamp}.csv", mode="w", newline="", encoding="utf-8")
writerlive = csv.writer(filelive)
writerlive.writerow(headers)

filesteady = open(f"TestValues/liveVals_steadyState_{timestamp}.csv", mode="w", newline="", encoding="utf-8")
writersteady = csv.writer(filesteady)
writersteady.writerow(headers)



try : 
    while sensor.isOnline():
        if not showResistance:
            thermistor1_temp, T1_err_plus, T1_err_minus = thermistor_temperature(channel1.get_currentValue())
            thermistor2_temp, T2_err_plus, T2_err_minus = thermistor_temperature(channel2.get_currentValue())
            thermistor3_temp, T3_err_plus, T3_err_minus = thermistor_temperature(channel3.get_currentValue())
            thermistor4_temp, T4_err_plus, T4_err_minus = thermistor_temperature(channel4.get_currentValue())
            thermistor5_temp, T5_err_plus, T5_err_minus = thermistor_temperature(channel5.get_currentValue())
        else:
            thermistor1_temp = channel1.get_currentValue()
            thermistor2_temp = channel2.get_currentValue()
            thermistor3_temp = channel3.get_currentValue()
            thermistor4_temp = channel4.get_currentValue()
            thermistor5_temp = channel5.get_currentValue()
            T1_err_plus = 0
            T2_err_plus = 0
            T3_err_plus = 0
            T4_err_plus = 0
            T5_err_plus = 0

        print("| 1: " + "%2.3f " % thermistor1_temp + \
              "| 2: " + "%2.3f " % thermistor2_temp + \
              "| 3: " + "%2.3f " % thermistor3_temp + \
              "| 4: " + "%2.3f " % thermistor4_temp + \
              "| 5: " + "%2.3f " % thermistor5_temp + \
              "| deg C |")

              
        rows.append([thermistor1_temp, max(T1_err_plus, T1_err_minus), thermistor2_temp, max(T2_err_plus, T2_err_minus), thermistor3_temp, max(T3_err_plus, T3_err_minus), thermistor4_temp, max(T4_err_plus, T4_err_minus), thermistor5_temp, max(T5_err_plus, T5_err_minus), get_uptime()])
        writerlive.writerow([thermistor1_temp, max(T1_err_plus, T1_err_minus), thermistor2_temp, max(T2_err_plus, T2_err_minus), thermistor3_temp, max(T3_err_plus, T3_err_minus), thermistor4_temp, max(T4_err_plus, T4_err_minus), thermistor5_temp, max(T5_err_plus, T5_err_minus), get_uptime()])
        filelive.flush()
        if detect_steadyState(thermistor4_temp):
            print("STEADY STATE DETECTED!!!!, saving to steadyStateArray")
            steadyStateArray.append([thermistor1_temp, max(T1_err_plus, T1_err_minus), thermistor2_temp, max(T2_err_plus, T2_err_minus), thermistor3_temp, max(T3_err_plus, T3_err_minus), thermistor4_temp, max(T4_err_plus, T4_err_minus), thermistor5_temp, max(T5_err_plus, T5_err_minus), get_uptime()])
            writersteady.writerow([thermistor1_temp, max(T1_err_plus, T1_err_minus), thermistor2_temp, max(T2_err_plus, T2_err_minus), thermistor3_temp, max(T3_err_plus, T3_err_minus), thermistor4_temp, max(T4_err_plus, T4_err_minus), thermistor5_temp, max(T5_err_plus, T5_err_minus), get_uptime()])
            filesteady.flush()

        YAPI.Sleep(int(1000 / int(samplingFreq)))

except KeyboardInterrupt:
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")

    with open(f"readVals_{timestamp}.csv", mode="w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(headers)  # Writes a single header row
        writer.writerows(rows)    # Writes all data rows at once
    with open(f"steadyState_{timestamp}.csv", mode="w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(headers)
        writer.writerows(steadyStateArray)   
    YAPI.FreeAPI()
