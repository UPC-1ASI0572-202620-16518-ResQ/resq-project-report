workspace "ResQ - User Management (Profiles)" "Implemented components verified against Sprint 3 source code" {
    model {
        web = softwareSystem "ResQ Web Application" "Angular client; authenticated organization-scoped HTTP requests."
        resq = softwareSystem "ResQ" "ResQ platform" {
            api = container "ResQ Cloud RESTful API" "Modular monolith; components shown are part of the same deployed API." "ASP.NET Core 10" {
                group "Interface Layer" {
                    rest = component "UserProfilesController" "GET me/id; PUT contact-info for authenticated user." "C# component"
                    facade = component "ProfilesContextFacade" "CreateUserProfile called by IAM after registering User." "C# component"
                }
                group "Application Layer" {
                    cmd = component "UserProfileCommandService" "Create profile and update contact information." "C# component"
                    query = component "UserProfileQueryService" "Get profile by int user id." "C# component"
                }
                group "Domain Layer" {
                    model = component "UserProfile" "Owns FullName, ContactInformation and UserPreferences; no name/preferences write endpoint." "C# component"
                }
                group "Infrastructure Layer" {
                    repo = component "UserProfileRepository / UnitOfWork" "EF Core persistence of owned objects in user_profiles table." "C# component"
                }
                iam = component "IAM registration / authorization" "Provides int User.Id and authenticated request identity. Profile id matches by convention." "Bounded context integration"
            }
            database = container "ResQ Cloud Database" "Context tables share the application MySQL database." "MySQL / EF Core" {
                tags "Database"
            }
        }
        web -> rest "Read profile / edit contact" "HTTPS / JSON"
        iam -> facade "Create associated profile" "In-process C#"
        iam -> rest "Supply authenticated User context" "Middleware"
        rest -> cmd "Handle contact update"
        rest -> query "Handle profile query"
        facade -> cmd "Handle CreateUserProfileCommand"
        cmd -> model "Create / mutate profile"
        cmd -> repo "Persist profile"
        query -> repo "Find profile by id"
        repo -> database "Read / write user_profiles" "EF Core / MySQL"
    }
    views {
        component api "Components" {
            include *
            autoLayout lr 300 180
            title "User Management (Profiles) - Component Diagram"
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
