workspace "ResQ - Incident Management" "Implemented components verified against Sprint 3 source code" {
    model {
        web = softwareSystem "ResQ Web Application" "Angular client; authenticated organization-scoped HTTP requests."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ Cloud RESTful API" "Modular monolith; components shown are part of the same deployed API." "ASP.NET Core 10" {
                group "Interface Layer" {
                    rest = component "IncidentsController" "Organization-scoped CRUD/query, assign/me, release, actions, verify-safe, resolve and close. Volunteer controls operational writes." "C# component"
                    facade = component "IncidentContextFacade" "CreateIncidentForDetection called by Risk Detection for located critical risks." "C# component"
                }
                group "Application Layer" {
                    cmd = component "IncidentCommandService" "Validate location/ownership; assign, record actions, verify server safety, resolve and close." "C# component"
                    query = component "IncidentQueryService" "Get scoped incident or historical incidents with optional zone." "C# component"
                }
                group "Domain Layer" {
                    model = component "Incident / IncidentHumanAction / IncidentSafetyVerification" "Active/InProgress/Resolved/Closed lifecycle; critical resolution invariants; traceable child records." "C# component"
                }
                group "Infrastructure Layer" {
                    repo = component "IncidentRepository / UnitOfWork" "EF aggregate persistence including actions and verifications. No event broker or event-log table." "C# component"
                }
                risk = component "Risk Detection publisher / query services" "Creates critical incidents; provides linked detection, evidence and current/superseding rules." "Bounded context integration"
                monitor = component "MonitoringQueryService" "Latest measured variable for server-side verification." "Bounded context integration"
                devices = component "DevicesContextFacade" "Check active device and current zone assignment." "Bounded context integration"
                buildings = component "BuildingsContextFacade" "Check organization-scoped zone exists." "Bounded context integration"
            }
            database = container "ResQ Cloud Database" "Context tables share the application MySQL database." "MySQL / EF Core" {
                tags "Database"
            }
        }
        web -> rest "Manage incident lifecycle" "HTTPS / JSON"
        rest -> cmd "Delegate operational commands"
        rest -> query "Delegate reads"
        risk -> facade "Create critical located incident" "In-process C#"
        facade -> cmd "Create linked incident"
        cmd -> risk "Get evidence / applicable detection rules"
        cmd -> monitor "Get readings for safety verification"
        cmd -> devices "Validate evidence device"
        cmd -> buildings "Validate incident zone"
        cmd -> model "Apply lifecycle / safety rules"
        cmd -> repo "Persist aggregate changes / trace"
        query -> repo "Read incident aggregate"
        repo -> database "Read / write three Incident tables" "EF Core / MySQL"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "Incident Management - Component Diagram"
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
