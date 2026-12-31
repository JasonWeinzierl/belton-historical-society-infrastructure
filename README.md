# Belton Historical Society infrastructure

Shared infrastructure for all Belton Historical Society services.

## Provision

```sh
tenv tofu install
az login

./LoadDotEnv.ps1
# or `set -a && source .env && set +a` in bash

cd environments/shared
tofu init
tofu apply

cd ../staging
../../LoadDotEnv.ps1 staging
tofu init
tofu apply

cd ../production
../../LoadDotEnv.ps1 production
tofu init
tofu apply
```

## Getting Started

Populate environment variables:

* ARM_ACCESS_KEY
* ARM_SUBSCRIPTION_ID
* GITHUB_TOKEN (classic token with `repo` scope)
* AUTH0_DOMAIN
* AUTH0_CLIENT_ID
* AUTH0_CLIENT_SECRET
* SENDGRID_API_KEY (needs Full Access. We will use this API key to create additional API keys for Mail Send.)
* NAMECHEAP_USER_NAME
* NAMECHEAP_API_USER
* NAMECHEAP_API_KEY
* TF_VAR_DEPLOY_APP_CLIENT_ID
* TF_VAR_DEPLOY_APP_PRIVATE_KEY_BASE64

The `LoadDotEnv.ps1` script in this directory can help load these values from a `.env` file with Powershell.

### Manual Steps

The GitHub repo, the Azure subscription, the domain purchased through Namecheap, and several Auth0 resources are not managed in IaC.

#### Auth0 pre-provision

Auth0 Tenants cannot be created via terraform and must be created in their UI first.

1. Create an Auth0 tenant for the desired environment.
2. Create a Machine to Machine Application for terraform to use named "Terraform Provider Auth0" (name must be exact so we can reference it).
3. Authorize the new application to call the Auth0 Management API with all scopes.
4. Use the resulting credentials to populate the required environment variables above.

#### Auth0 post-provision

After provisioning, you'll need to manually delete the auto-created connections in Auth0's UI.
This is both a database connection and a google-oauth2 connection.

#### Namecheap API Access

Namecheap API Access must be enabled.

1. Go to Profile -> Tools -> API Access
2. Set API Access to ON
3. Use the given API Key for NAMECHEAP_API_KEY
4. Add your current machine's IP address to the whitelist.

#### DNS propagation

Creating the hostname bindings may fail until DNS updates have propagated.

#### GitHub App

`bhs-astro` needs a GitHub App that cannot be created via terraform.

1. New GitHub App named `bhs-astro-deploy`.
2. Homepage URL: `https://github.com/JasonWeinzierl/bhs-astro`
3. Uncheck the Webhook option.
4. Permissions: Actions to Read & write, Contents to Read-only.
5. Where can this GitHub App be installed? Only on this account.

Once created:

1. Copy the Client ID into your `.env` as TF_VAR_DEPLOY_APP_CLIENT_ID.
2. Go to Credentials -> Key pairs and click New key.
3. Encode the downloaded `.pem` file with `base64 -w0 path/to/key.pem` and put it in `.env` as TF_VAR_DEPLOY_APP_PRIVATE_KEY_BASE64.

Then install it:

1. Install App -> Only select repositories -> choose:
    * `bhs-astro`
    * `bhs-astro-content-staging`
    * `bhs-astro-content-production`
2. Apply terraform so populate necessary GitHub secrets in those repositories.

## Standards

* Names should be `bhs-{environment}-{application (if app specific)}-{resource abbreviation}`
  * ...unless the resource has different naming requirements.
* Follow abbreviations recommendations: [https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/azure-best-practices/resource-abbreviations]
* App Configuration labels should be the .NET environment in lower case.
