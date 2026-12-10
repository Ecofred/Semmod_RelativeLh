<# Install the tools #>
    if (-not (Test-Path .\env)) {
        python.exe -m venv env
    }
    # activate the virtual environment
    .\env\Scripts\Activate.ps1
    # install the required packages
    python.exe -m pip install --upgrade pip    
    pip install -r requirements.txt
    Install-Module powershell-yaml -Force -Scope CurrentUser
    dotnet tool restore


<## authenticate with Azure CLI and tools #>
    az login --output none # Adapt to the way you login
    fab auth login --azure-cli

<## Setup variables #>

    $Environment = "DEV"
    $lakehouseName = 'lh'
    $semanticModelName = "SemMod"
    $configPath = "ws/Semmod_RelativeLh-ws-config.yml"

    Import-Module powershell-yaml
    $config = Get-Content $configPath -Raw | ConvertFrom-Yaml
    $workspaceName = $config.core.workspace.$Environment

    $configPath = "./ws/${workspaceName}-ws-config.yml"
    $scriptPath = "./arti/${lakehouseName}_${Environment}_deploy.sql" 

    
<## Deploy the WS items #>
    fab deploy --config $configPath --target_env $Environment -f


<## Get workspace & lakehouse information #>
    $lh_resp = fab get "$workspaceName.Workspace/$lakehouseName.Lakehouse" -f -q '.' --json
    $lh_info = ($lh_resp | ConvertFrom-Json).result.data[0]
    $lhSqlEndpoint = $lh_info.properties.sqlEndpointProperties.connectionString
        write-host "$lhSqlEndpoint"


            
    dotnet build "sqlproj/$lakehouseName" -c $Environment
    
    $AzResource = "https://database.windows.net/"
    $AzAccessToken = az account get-access-token --resource $AzResource --query accessToken -o tsv
    if ($LASTEXITCODE -ne 0) {throw "Azure login failed with exit code $LASTEXITCODE"}

    dotnet sqlpackage /action:script `
        /sourcefile:"sqlproj/$lakehouseName/bin/${Environment}/${lakehouseName}.dacpac" `
        /TargetServerName:"$lhSqlEndpoint" `
        /TargetDatabaseName:"$lakehouseName" `
        /AccessToken:"$AzAccessToken" `
        /DeployScriptPath:"$scriptPath" `
        /DeployReportPath:"$scriptPath.report.xml"

    # import the xml as a powershell object
    [xml]$DeployReport = Get-Content "$scriptPath.report.xml"
    # print it to the console as text
    $DeployReport.SelectNodes('//*') | ForEach-Object {
        ('  ' * ($_.SelectNodes('ancestor::*').Count)) + '├─ ' + $_.Name + ' : ' + $_.Value + " - " + $_.Type
    }


    # execute the deployment script
    sqlcmd -S "$lhSqlEndpoint" -d "$lakehouseName" -G -P $AzAccessToken -i "$scriptPath"


<## Refresh the semantic model #>

    $sm_resp = fab get "$workspaceName.Workspace/$semanticModelName.SemanticModel" -f -q '.' --json
    $sm_info = ($sm_resp | ConvertFrom-Json).result.data[0]
    # inject the $sm_info.
    $workspaceId = $sm_info.workspaceId
    $semanticModelId = $sm_info.id
    $refreshStart_resp = fab api -A powerbi -X post "groups/${workspaceId}/datasets/${semanticModelId}/refreshes" --show_headers -i '{"retryCount":"1","timeout":"00:20:00"}'

    # check the status
    $refreshId = ($refreshStart_resp | ConvertFrom-Json).headers.RequestId
    $refreshStatus_resp = fab api -A powerbi -X get "groups/$WorkspaceId/datasets/$SemanticModelId/refreshes/$refreshId" # --show_headers
    $refreshStatus = ($refreshStatus_resp | ConvertFrom-Json)
    $refreshStatus

