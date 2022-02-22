workspace "Nautilus Wallet & CBDC Suite" {

    !identifiers hierarchical

    model {
        account_owner = person "Account Owner" "Owns wallet, with ledger and CBDC accounts."

        ledger = softwareSystem "Ledger" "Blockchain network providing a governed asset." External,Store

        # Systems:

        enterprise "Nautilus" {
            wallet = softwareSystem "Wallet App" "Allows account holders to access and transact using their wallets." App {
                client = container "Connector App" "Connects owner to wallet enclave." "Ionic Angular" MobileApp
                server = container "Enclave Server" "Hosts wallet enclaves, and processes authorised wallet operations." "Rust, SGX"
                storage = container "Sealed Storage" "Stores enclave-sealed wallet data" "Key–value database" Store

                client -> server "Exchanges sealed wallet operations with" "API (HTTP / MessagePack)"
                server -> storage "Retrieves and updates wallet data using" "Key–value API"
            }
            cbdc_services = softwareSystem "CBDC Services" "Provides CBDC-related operations." {
                task_queue = container "Task queue" "Provides tasking and coordination for service workers." "Celery"

                group "Service workers" {
                    accounts = container "Account creation & recovery worker" "Implements the CBDC account creation and recovery processes and policies." Rust?
                    monitoring = container "Account monitoring worker" "Monitors ledger for account activity." Rust?
                # }
                # group "Supporting service workers" {
                    ledgering = container "CBDC asset worker" "Signs and submits CBDC asset transactions (freezing, clawback)." Rust?
                    messaging = container "Messaging worker" "Dispatches SMS / WhatsApp messages to account holders' devices." Rust?
                    kyc = container "KYC worker" "Dispatches KYC requests to KYC service provider." Rust?

                }

                # Relationships:

                accounts -> ledgering "Activates ledger accounts for CBDC"
                accounts -> messaging "Verifies phone number access using OTP"
                accounts -> kyc "Verifies account holder identity using"

                monitoring -> messaging "Sends account activity notifications"

            }
        }

        group "External services" {
            messaging_service = softwareSystem "Messaging Service" "Delivers messages to mobile devices. (Twilio)" External
            kyc_service = softwareSystem "KYC Service" "Verifies identities of new account owners for KYC compliance. (Onfido)" External
        }

        # Relationships: Account Owner

        account_owner -> wallet.client "Transacts using" "web / mobile"
        wallet.client -> cbdc_services.accounts "Creates & recovers CBDC account using" "Web API"

        # Relationships: External services

        cbdc_services.kyc -> kyc_service "Verifies identity using" "SDK API"
        kyc_service -> account_owner "Verifies identify of" "device camera"

        cbdc_services.messaging -> messaging_service "Sends messages using" "SDK API"
        messaging_service -> account_owner "Delivers messages to" "SMS / WhatsApp"

        # Relationships: Ledger

        wallet.client -> ledger "Reads state & submits transactions to" "owner-signed transactions"
        cbdc_services -> ledger "Reads state & submits transactions to"
        cbdc_services.ledgering -> ledger "Submits asset transactions to" "CBDC-signed transactions"
        cbdc_services.monitoring -> ledger "Reads account activity from" "account queries"


    }

    views {
        systemLandscape {
            include *
            autoLayout
        }

        container "wallet" {
            include *
            autoLayout
        }
        container "cbdc_services" {
            include *
            autoLayout
        }

        theme default

        styles {
            # Increase the default text size and contrast
            # Add Nautilus brand colours
            element Element {
                fontSize 32
            }
            element Person {
                background #003450
                fontSize 30
            }
            element "Software System" {
                background #003450
            }
            element Container {
                background #209c95
            }
            relationship Relationship {
                width 350
                fontSize 32
                color #444444
            }

            # Modifier: external systems with gray background
            element External {
                background #777777
            }

            # Additional shapes
            element App {
                shape WebBrowser
            }
            element MobileApp {
                shape MobileDevicePortrait
            }
            element Store {
                shape Cylinder
            }
        }
    }

}
