# Description

This project present how to point to bind a lakehouse to a SemanticModel
with less parameter and more flexibilyt than e.g. Sql.Database()

# Sources
What helped me to hack Semmod relative ref

- [Reddit Post](https://www.reddit.com/r/MicrosoftFabric/comments/1ygn7u5/workarounds_for_sql_endpoint_changes_breaking/): [u/radioblaster](https://www.reddit.com/user/radioblaster/) pointing the Lakehouse.Contents() connenctor
- [connector-lakehouse-overview](https://learn.microsoft.com/en-us/fabric/data-factory/connector-lakehouse-overview): The official doc
- [Three ways to import Lakehouse data into a semantic model](https://aboerg.dev/Posts/2025/Three+ways+to+import+Lakehouse+data+into+a+semantic+model): Nice blog on the connector
- [lakehouse#using-relative-references](https://learn.microsoft.com/en-us/fabric/data-factory/connector-lakehouse#using-relative-references): as of the current commit it was the only doc pointing at the current workspace ref

# Getting Started

## Tools
az, dotnet, sqlcmd, python, fab cli, pwsh

## Todo
- create your target workspace
- create a Cloud Connection of Type "Lakehouse"
- adapt the fabric cicd `.*-ws-config.yml` & `.*-ws-parameter.yml` with your setup
- run the `setup.ps1` file in powershell