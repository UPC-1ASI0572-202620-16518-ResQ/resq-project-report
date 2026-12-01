workspace "ResQ - Monitoring - ESP32 Edge" "Implemented components verified against Sprint 3 source code" {
    model {
        thingspeak = softwareSystem "ThingSpeak" "Managed IoT channel; receives telemetry. No actuator command subscription is implemented."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ ESP32 Firmware" "Local sensing, response and telemetry publication." "Arduino C++ / ESP32" {
                group "Interface Layer" {
                    sensors = component "GasDetector / TemperatureSensor / MotionDetector" "MQ-2 ADC, DHT temperature/humidity and PIR motion; real sensor selection by route." "Arduino drivers"
                    controls = component "PushButton / SerialConsole" "BOOT and serial commands for demo selection, local silence and display navigation." "Local input"
                }
                group "Application Layer" {
                    app = component "ResQMonitorDevice" "Schedule sensing, motion hold/latch, local state/UI and nonblocking publication." "Arduino C++"
                }
                group "Domain Layer" {
                    data = component "SafetyStatusRecord" "Gas ADC, temperature, RSSI, alarm flag, motion, humidity and source/status labels." "C++ telemetry snapshot"
                    demo = component "SensorSimulator / DemoController" "Explicit real/simulated/demo routes and scenario overlays; source label preserved." "C++ local model"
                }
                group "Infrastructure Layer" {
                    wifi = component "WiFiConnection" "Wi-Fi reconnect, RSSI and network-time synchronization for TLS." "Wi-Fi / NTP"
                    pub = component "ThingSpeakPublisher / ThingSpeakTelemetry / ThingSpeakMqtt" "Dedicated FreeRTOS publication task; field1-6 payload; MQTT default, HTTP explicitly configured alternative." "MQTT 3.1.1 / TLS"
                    display = component "OledStatusDisplay / StatusLed / AlarmBuzzer" "Display readings and local risk/status indicators; local loop remains independent of network." "I2C / GPIO"
                }
            }
        }
        sensors -> app "Provide sampled values" "ADC / DHT / digital GPIO"
        controls -> app "Provide local actions"
        app -> demo "Apply selected route / overlay"
        app -> data "Build valid labeled snapshot"
        app -> display "Update local UI / response"
        app -> wifi "Update connection state"
        app -> pub "Submit snapshot to queue"
        pub -> data "Serialize fields1-6 and status"
        pub -> wifi "Use available connection"
        pub -> thingspeak "Publish channels/{channelId}/publish; QoS0 submission is not cloud acknowledgement" "MQTT / TLS :8883"
        pub -> thingspeak "Explicit HTTP transport option, not automatic fallback" "HTTP API"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "Monitoring - ESP32 Edge - Component Diagram"
        }
        styles {
            element "Element" {
                color "#FFFFFF"
                stroke "#42566A"
                fontSize 22
            }
            element "Software System" {
                background "#08427B"
            }
            element "Container" {
                background "#438DD5"
            }
            element "Component" {
                background "#85BBF0"
                color "#071B2C"
            }
            element "Database" {
                shape Cylinder
            }
            element "Boundary" {
                color "#DDDDDD"
            }
            relationship "Relationship" {
                color "#AAAAAA"
                style Dashed
                fontSize 18
                width 350
            }
        }
        properties {
            "plantuml.skinparams" "backgroundColor=#111111,defaultFontName=Arial,defaultFontSize=16,packageFontColor=#DDDDDD,ArrowColor=#AAAAAA,dpi=150,shadowing=false"
        }
    }
}
