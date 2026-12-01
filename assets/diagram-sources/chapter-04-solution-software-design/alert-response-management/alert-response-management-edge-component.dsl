workspace "ResQ - Alert & Response - ESP32 Local Signaling" "Implemented components verified against Sprint 3 source code" {
    model {
        thingspeak = softwareSystem "ThingSpeak" "Managed IoT channel; receives telemetry. No actuator command subscription is implemented."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ ESP32 Firmware" "Local sensing, response and telemetry publication." "Arduino C++ / ESP32" {
                group "Interface Layer" {
                    inputs = component "GasDetector / TemperatureSensor / MotionDetector" "Read gas ADC, temperature/humidity and PIR; local risk inputs." "Arduino drivers"
                    controls = component "PushButton / SerialConsole" "Local alarm silence and explicit demo controls. No cloud authorization receiver." "Local input"
                }
                group "Application Layer" {
                    app = component "ResQMonitorDevice" "evaluateState() and applyOutputs() drive local signaling independently of cloud connectivity." "Arduino C++"
                }
                group "Domain Layer" {
                    rules = component "ResQConfig / DemoController" "Local thresholds, warm-up, hysteresis, latches and explicit simulation route selection." "Compile-time/local state"
                }
                group "Infrastructure Layer" {
                    outputs = component "StatusLed / AlarmBuzzer / OledStatusDisplay" "Visual, acoustic and OLED local warnings; no valve/sprinkler dispatcher is implemented." "GPIO / I2C"
                    pub = component "ThingSpeakPublisher" "Publish alarm flag and source-tagged environmental snapshot. No local SQLite or response-execution store." "FreeRTOS / MQTT"
                    wifi = component "WiFiConnection" "Network availability; local warning logic continues offline." "Wi-Fi"
                }
            }
        }
        inputs -> app "Provide risk inputs"
        controls -> app "Silence / select local mode"
        app -> rules "Evaluate local thresholds / latches"
        app -> outputs "Apply local response" "GPIO / I2C"
        app -> pub "Submit alarm/measurement snapshot"
        pub -> wifi "Use network connection"
        pub -> thingspeak "Publish telemetry, not actuator authorization/result events" "MQTT / TLS :8883 (HTTP option)"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "Alert & Response - ESP32 Local Signaling - Component Diagram"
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
