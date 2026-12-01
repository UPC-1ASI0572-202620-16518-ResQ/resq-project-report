workspace "ResQ - Device Management" "Implemented components verified against Sprint 3 source code" {
    model {
        web = softwareSystem "ResQ Web Application" "Angular client; authenticated organization-scoped HTTP requests."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ Cloud RESTful API" "Modular monolith; components shown are part of the same deployed API." "ASP.NET Core 10" {
                group "Interface Layer" {
                    rest = component "DevicesManagementController" "Register, query, update, replace capabilities, assign location and change administrative status." "C# component"
                    facade = component "DevicesContextFacade" "Expose DeviceCatalogEntry and capabilities to consuming contexts." "C# component"
                }
                group "Application Layer" {
                    cmd = component "DeviceCommandService" "Validate code uniqueness, capabilities and organization-scoped location assignment." "C# component"
                    query = component "DeviceQueryService" "Find by id/external reference and paged device queries." "C# component"
                }
                group "Domain Layer" {
                    model = component "Device / DeviceCapability" "Assignment, specifications, external reference and capability definitions; Active/Inactive/Retired." "C# component"
                }
                group "Infrastructure Layer" {
                    repo = component "DeviceRepository / UnitOfWork" "EF repository persists device and capability collection. No outbox is configured." "C# component"
                }
                buildings = component "BuildingsContextFacade" "Validate active building and optional zone in organization." "Bounded context integration"
                clients = component "Monitoring / Risk / Alerts / Connectivity / Incidents" "In-process consumers of device catalog, assignment and capability metadata." "Bounded context integration"
            }
            database = container "ResQ Cloud Database" "Context tables share the application MySQL database." "MySQL / EF Core" {
                tags "Database"
            }
        }
        web -> rest "Manage device catalog" "HTTPS / JSON"
        rest -> cmd "Handle writes"
        rest -> query "Handle reads"
        clients -> facade "GetDeviceCatalogEntry" "In-process C#"
        facade -> query "Read scoped device"
        cmd -> buildings "Validate assignment" "In-process C#"
        cmd -> model "Create / update aggregate"
        cmd -> repo "Load / save device"
        query -> repo "Query catalog"
        repo -> database "Read / write devices and capabilities" "EF Core / MySQL"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "Device Management - Component Diagram"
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
