workspace "ResQ - Subscriptions" "Implemented components verified against Sprint 3 source code" {
    model {
        web = softwareSystem "ResQ Web Application" "Angular client; authenticated organization-scoped HTTP requests."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ Cloud RESTful API" "Modular monolith; components shown are part of the same deployed API." "ASP.NET Core 10" {
                group "Interface Layer" {
                    rest = component "SubscriptionsController" "Authenticated organization-scoped create/get/renew/cancel/expire operations." "C# component"
                    facade = component "SubscriptionsContextFacade" "HasActiveSubscription reads the organization subscription and checks IsActive()." "C# component"
                }
                group "Application Layer" {
                    cmd = component "SubscriptionCommandService" "Create/cancel/expire/renew; check existing Active status before creation." "C# component"
                    query = component "SubscriptionQueryService" "Read by organization or subscription id plus organization." "C# component"
                }
                group "Domain Layer" {
                    model = component "Subscription" "SubscriptionId; Active/Cancelled/Expired; date interval and renewal rules." "C# component"
                }
                group "Infrastructure Layer" {
                    repo = component "SubscriptionRepository / UnitOfWork" "EF persistence; no payment provider or automatic expiry job." "C# component"
                }
                iam = component "IAM authenticated request context" "Supplies User and OrganizationId to protected REST requests." "Bounded context integration"
            }
            database = container "ResQ Cloud Database" "Context tables share the application MySQL database." "MySQL / EF Core" {
                tags "Database"
            }
        }
        web -> rest "Manage subscription" "HTTPS / JSON"
        iam -> rest "Supply organization context" "Middleware"
        rest -> cmd "Handle lifecycle commands"
        rest -> query "Handle scoped queries"
        facade -> query "Get subscription"
        facade -> model "Evaluate IsActive()"
        cmd -> model "Apply lifecycle rules"
        cmd -> repo "Find / persist subscription"
        query -> repo "Query subscription"
        repo -> database "Read / write subscriptions" "EF Core / MySQL"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "Subscriptions - Component Diagram"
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
