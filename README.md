# Description

This project shows how to bind a lakehouse to a semantic model using fewer
parameters and with more flexibility than, for example, Sql.Database().

# Sources
Resources that helped me explore relative references in Semmod:

- [Reddit post](https://www.reddit.com/r/MicrosoftFabric/comments/1ygn7u5/workarounds_for_sql_endpoint_changes_breaking/): [u/radioblaster](https://www.reddit.com/user/radioblaster/) discusses the Lakehouse.Contents() connector.
- [connector-lakehouse-overview](https://learn.microsoft.com/en-us/fabric/data-factory/connector-lakehouse-overview): The official documentation.
- [Three ways to import Lakehouse data into a semantic model](https://aboerg.dev/Posts/2025/Three+ways+to+import+Lakehouse+data+into+a+semantic+model): A helpful blog post about the connector.
- [lakehouse#using-relative-references](https://learn.microsoft.com/en-us/fabric/data-factory/connector-lakehouse#using-relative-references): As of the current commit, this was the only documentation referring to the current workspace reference.

# Getting Started

## Tools

az, dotnet, sqlcmd, python, fab cli, pwsh

## Instruction
- Create your target workspace.
- Create a cloud connection of type "Lakehouse."
- Adapt the Fabric CI/CD `.*-ws-config.yml` and `.*-ws-parameter.yml` files to your setup.
- Run the `setup.ps1` file in PowerShell.