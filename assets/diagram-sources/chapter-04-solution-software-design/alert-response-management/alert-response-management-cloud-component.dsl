workspace "ResQ - Alert & Response Management - Cloud" "Implemented components verified against Sprint 3 source code" {
    model {
        web = softwareSystem "ResQ Web Application" "Angular client; authenticated organization-scoped HTTP requests."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ Cloud RESTful API" "Modular monolith; components shown are part of the same deployed API." "ASP.NET Core 10" {
                group "Interface Layer" {
                    rest = component "AlertsController" "GET alerts/details/executions, POST alert generation, human authorization decisions." "C# component"
                    policies = component "ResponsePoliciesController" "GET/PUT organization or zone policy; volunteer writes; accesses AppDbContext directly." "C# component"
                    facade = component "AlertsContextFacade" "ACL selects active ResponsePolicy (zone before organization), builds action snapshots and generates alert." "C# component"
                }
                group "Application Layer" {
                    commands = component "AlertCommandService / ResponseExecutionCommandService" "Generate immutable alert and requests; validate location and actuation capabilities; persist human decisions." "C# component"
                    queries = component "AlertQueryService / ResponseExecutionQueryService" "Retrieve organization-scoped alert history and requested actions." "C# component"
                    status = component "AlertOperationalStatusService" "Compute ACTIVE/CLEARED from risk source, newer same-variable observations, connectivity or correlation window." "C# component"
                }
                group "Domain Layer" {
                    domain = component "Alert / ResponseExecution / ResponsePolicy" "Notification deliveries, context and action/authorization value objects. No physical dispatcher or delivery transport." "C# component"
                }
                group "Infrastructure Layer" {
                    repo = component "AlertRepository / ResponseExecutionRepository" "EF repositories plus shared UnitOfWork/AppDbContext; policies accessed directly." "C# component"
                }
                risk = component "Risk Detection" "Calls alert facade on detection/severity escalation; exposes GetDetectionSourceAsync." "Bounded context integration"
                monitor = component "MonitoringQueryService" "Returns persisted device measurement history for operational status." "Bounded context integration"
                connect = component "ConnectivityContextFacade / ConnectivityCommandService" "Resolves sensor status; timeout processing generates disconnection alerts." "Bounded context integration"
                buildings = component "BuildingsContextFacade" "Validates organization-scoped active building/zone assignment." "Bounded context integration"
                devices = component "DevicesContextFacade" "Returns active device catalog and Actuation capability." "Bounded context integration"
            }
            database = container "ResQ Cloud Database" "Context tables share the application MySQL database." "MySQL / EF Core" {
                tags "Database"
            }
        }
        web -> rest "Review alerts and decide authorization" "HTTPS / JSON"
        web -> policies "Manage response policies" "HTTPS / JSON"
        rest -> commands "Delegate writes"
        rest -> queries "Delegate queries"
        rest -> status "Derive operational status"
        risk -> facade "Generate risk alert" "In-process C#"
        connect -> facade "Generate timeout alert" "In-process C#"
        facade -> commands "Handle GenerateAlertCommand"
        facade -> database "Select ResponsePolicy" "EF Core / MySQL"
        policies -> database "Query / upsert ResponsePolicy" "EF Core / MySQL"
        commands -> domain "Apply aggregate rules"
        commands -> buildings "Validate assignment"
        commands -> devices "Validate active actuation target"
        commands -> repo "Persist alert / requests / decision"
        queries -> repo "Query history"
        repo -> database "Read / write context tables" "EF Core / MySQL"
        status -> risk "Get detection source"
        status -> monitor "Get later same-variable measurements"
        status -> connect "Get effective connection status"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "Alert & Response Management - Cloud - Component Diagram"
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
