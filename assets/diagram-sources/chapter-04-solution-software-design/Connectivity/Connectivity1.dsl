workspace "ResQ - Connectivity Management" "Implemented components verified against Sprint 3 source code" {
    model {
        web = softwareSystem "ResQ Web Application" "Angular client; authenticated organization-scoped HTTP requests."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ Cloud RESTful API" "Modular monolith; components shown are part of the same deployed API." "ASP.NET Core 10" {
                group "Interface Layer" {
                    rest = component "ConnectivityController" "POST heartbeat; GET sensor status and offline sensors." "C# component"
                    facade = component "ConnectivityContextFacade" "RegisterDeviceHeartbeatAsync, read effective status and mark sensor offline." "C# component"
                }
                group "Application Layer" {
                    cmd = component "ConnectivityCommandService" "Validate active Device; register source heartbeat, detect timeout and generate alert through ACL." "C# component"
                    query = component "ConnectivityQueryService" "Scoped connection queries; use configured heartbeat timeout." "C# component"
                    timer = component "SensorTimeoutBackgroundService" "Hosted periodic timeout evaluation, with scoped command service." "C# component"
                }
                group "Domain Layer" {
                    model = component "SensorConnection / HeartbeatRecord" "Online, Offline, Timeout; optional SignalStrength; in-memory domain events." "C# component"
                }
                group "Infrastructure Layer" {
                    repo = component "SensorConnectionRepository / UnitOfWork" "EF Core connection and heartbeat persistence. DomainEvents ignored by mapping." "C# component"
                }
                devices = component "DevicesContextFacade" "Resolve active organization-scoped device." "Bounded context integration"
                alerts = component "AlertsContextFacade" "Generate SENSOR_DISCONNECTED alert on connection loss." "Bounded context integration"
                monitor = component "Monitoring / ThingSpeakImportWorker" "Consumes effective status; new fresh feed publication supplies source-time heartbeat." "Bounded context integration"
            }
            database = container "ResQ Cloud Database" "Context tables share the application MySQL database." "MySQL / EF Core" {
                tags "Database"
            }
        }
        web -> rest "Query connectivity / post heartbeat" "HTTPS / JSON"
        rest -> cmd "Register heartbeat"
        rest -> query "Read status"
        monitor -> facade "Record source heartbeat / get status" "In-process C#"
        facade -> cmd "Handle heartbeat / offline command"
        facade -> query "Query effective state"
        timer -> cmd "EvaluateSensorTimeoutsCommand"
        cmd -> devices "Validate active device"
        cmd -> model "Register heartbeat / timeout"
        cmd -> alerts "Generate disconnection alert" "In-process C#"
        cmd -> repo "Persist connection and heartbeats"
        query -> repo "Read connections"
        repo -> database "Read / write connection tables" "EF Core / MySQL"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "Connectivity Management - Component Diagram"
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
