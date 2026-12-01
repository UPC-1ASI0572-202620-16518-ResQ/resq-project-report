workspace "ResQ - Building Management" "Implemented components verified against Sprint 3 source code" {
    model {
        web = softwareSystem "ResQ Web Application" "Angular client; authenticated organization-scoped HTTP requests."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ Cloud RESTful API" "Modular monolith; components shown are part of the same deployed API." "ASP.NET Core 10" {
                group "Interface Layer" {
                    rest = component "BuildingsController" "Organization-scoped building, zone and floor REST operations." "C# component"
                    plans = component "FloorPlansController" "GET/PUT floor-plan JSON; validates building/floor, uses AppDbContext and optimistic concurrency." "C# component"
                    facade = component "BuildingsContextFacade" "ValidateAssignmentAsync and ZoneExistsAsync for other contexts." "C# component"
                }
                group "Application Layer" {
                    cmd = component "BuildingCommandService" "Register/update building and zones; add/update/remove floors through Building." "C# component"
                    query = component "BuildingQueryService" "Paged buildings/zones, building by zone and organization-scoped lookups." "C# component"
                }
                group "Domain Layer" {
                    model = component "Building / FloorPlanLayout" "Building owns Zone and Floor; separate layout aggregate stores JSON and Version." "C# component"
                }
                group "Infrastructure Layer" {
                    repo = component "BuildingRepository / UnitOfWork" "EF persistence; load floors/zones with building and save aggregate changes." "C# component"
                }
                clients = component "Devices / Alerts / Incidents / Monitoring profiles" "In-process consumers validate location through the Building facade." "Bounded context integration"
            }
            database = container "ResQ Cloud Database" "Context tables share the application MySQL database." "MySQL / EF Core" {
                tags "Database"
            }
        }
        web -> rest "Manage buildings / zones / floors" "HTTPS / JSON"
        web -> plans "Load / save floor plan" "HTTPS / JSON"
        rest -> cmd "Handle mutation commands"
        rest -> query "Handle queries"
        rest -> database "Check device/plan constraints when modifying floors" "EF Core / MySQL"
        plans -> query "Validate building and floor scope"
        plans -> model "Create / update layout"
        plans -> database "Persist FloorPlanLayout directly" "EF Core / MySQL"
        clients -> facade "Validate location" "In-process C#"
        facade -> query "Resolve scoped building / zone"
        cmd -> model "Apply building invariants"
        cmd -> repo "Load / save aggregate"
        query -> repo "Retrieve buildings / zones"
        repo -> database "Read / write buildings, zones, floors" "EF Core / MySQL"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "Building Management - Component Diagram"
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
