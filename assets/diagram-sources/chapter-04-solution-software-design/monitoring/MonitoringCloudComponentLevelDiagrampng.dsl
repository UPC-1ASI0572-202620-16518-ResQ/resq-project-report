workspace "ResQ - Monitoring - Cloud" "Implemented components verified against Sprint 3 source code" {
    model {
        web = softwareSystem "ResQ Web Application" "Angular client; authenticated organization-scoped HTTP requests."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ Cloud RESTful API" "Modular monolith; components shown are part of the same deployed API." "ASP.NET Core 10" {
                group "Interface Layer" {
                    rest = component "MonitoringController" "Record measurements; query building/zone/device status, current readings and history." "C# component"
                    profiles = component "ZoneMonitoringProfilesController" "GET/PUT zone monitoring rules; validates zones and delegates to Risk Detection rules." "C# component"
                    prototype = component "ThingSpeakPrototypeController" "Read latest ThingSpeak feed; cached projection, separate from durable import." "C# component"
                    facade = component "MonitoringContextFacade" "Expose zone condition to other contexts." "C# component"
                }
                group "Application Layer" {
                    cmd = component "MonitoringCommandService" "Validate active assigned device, variable capability and unit; save measurement/state then evaluate risk." "C# component"
                    query = component "MonitoringQueryService" "Read measurements/states; compute freshness and effective availability." "C# component"
                }
                group "Domain Layer" {
                    model = component "Measurement / DeviceMonitoringState / ZoneMonitoringState" "Separate aggregates with MeasurementValue and FreshnessPolicy; MonitoringStateService updates states." "C# component"
                }
                group "Infrastructure Layer" {
                    repo = component "MeasurementRepository / DeviceMonitoringStateRepository / ZoneMonitoringStateRepository" "MySQL persistence through AppDbContext and UnitOfWork." "C# component"
                    worker = component "ThingSpeakImportWorker" "Opt-in polling; baseline/historical policy; deduplicate persisted variable/timestamp per device." "C# component"
                    feed = component "ThingSpeakFeedClient / MeasurementMapper / HeartbeatPolicy" "HTTPS channel feed; map fields1-6; new recent source publication supplies heartbeat before ingestion." "C# component"
                }
                devices = component "DevicesContextFacade" "Validate catalog, assignment and measurement capability." "Bounded context integration"
                connect = component "ConnectivityContextFacade" "Register source-time heartbeat and query effective status." "Bounded context integration"
                risk = component "RiskDetectionContextFacade / DetectionRule services" "Evaluate observations, retrieve risk source and manage zone rule configuration." "Bounded context integration"
                buildings = component "BuildingsContextFacade" "Validate profile zone in organization." "Bounded context integration"
            }
            database = container "ResQ Cloud Database" "Context tables share the application MySQL database." "MySQL / EF Core" {
                tags "Database"
            }
        }
        thingspeak = softwareSystem "ThingSpeak" "Managed channel feed exposed over HTTPS; the API polls published telemetry."
        web -> rest "Read monitoring / submit measurement" "HTTPS / JSON"
        web -> profiles "Read / update zone profile" "HTTPS / JSON"
        web -> prototype "Read prototype latest" "HTTPS / JSON"
        rest -> cmd "RecordMeasurementCommand"
        rest -> query "Status/current/history queries"
        facade -> query "Get zone condition"
        profiles -> risk "Read / configure detection rules" "In-process C#"
        profiles -> buildings "Validate zone"
        prototype -> feed "Read cached latest feed"
        worker -> feed "Poll entries / map fields"
        feed -> thingspeak "GET channel feeds" "HTTPS / JSON"
        worker -> connect "Register new fresh source heartbeat" "In-process C#"
        worker -> cmd "Record mapped measurements"
        worker -> database "Check persisted duplicate" "EF Core / MySQL"
        cmd -> devices "Validate active device / capability"
        cmd -> connect "Read connectivity"
        query -> devices "Read catalog"
        query -> connect "Read effective availability"
        cmd -> model "Update aggregates with state service"
        cmd -> repo "Commit observations and state"
        query -> repo "Read historical/current data"
        cmd -> risk "Evaluate after persistence" "In-process C#"
        repo -> database "Read / write three Monitoring tables" "EF Core / MySQL"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "Monitoring - Cloud - Component Diagram"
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
