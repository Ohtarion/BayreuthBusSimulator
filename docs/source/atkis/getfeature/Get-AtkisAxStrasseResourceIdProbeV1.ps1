[CmdletBinding()]
param(
    [Parameter()]
    [ValidatePattern('^[A-Za-z0-9._-]+$')]
    [string]$ResourceId = 'DEBYBDLMIR0000FL'
)

$ErrorActionPreference = 'Stop'

$serviceUrl = 'https://geoservices.bayern.de/wfs/v1/ogc_atkis_basisdlm.cgi'
$expectedIdentifier = 'urn:adv:oid:' + $ResourceId
$advNamespace = 'http://www.adv-online.de/namespaces/adv/gid/7.1'

function ConvertTo-QueryValue {
    param([Parameter(Mandatory = $true)][string]$Value)
    return [Uri]::EscapeDataString($Value)
}

function Write-NewFileBytes {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][byte[]]$Bytes
    )

    $stream = [System.IO.File]::Open(
        $Path,
        [System.IO.FileMode]::CreateNew,
        [System.IO.FileAccess]::Write,
        [System.IO.FileShare]::None
    )
    try {
        $stream.Write($Bytes, 0, $Bytes.Length)
    }
    finally {
        $stream.Dispose()
    }
}

function Get-PropertyTexts {
    param(
        [Parameter(Mandatory = $true)][System.Xml.XmlNode]$Feature,
        [Parameter(Mandatory = $true)][string]$LocalName
    )

    $nodes = $Feature.SelectNodes(".//*[local-name()='$LocalName']")
    if ($nodes.Count -eq 0) {
        return @('<not present>')
    }
    return @($nodes | ForEach-Object { $_.InnerText.Trim() })
}

$parameters = [ordered]@{
    SERVICE    = 'WFS'
    VERSION    = '2.0.0'
    REQUEST    = 'GetFeature'
    TYPENAMES  = 'adv:AX_Strasse'
    NAMESPACES = 'xmlns(adv,' + $advNamespace + ')'
    RESOURCEID = $ResourceId
    COUNT      = '1'
}

$query = foreach ($key in $parameters.Keys) {
    '{0}={1}' -f $key, (ConvertTo-QueryValue -Value ([string]$parameters[$key]))
}
$requestUrl = '{0}?{1}' -f $serviceUrl, ($query -join '&')

$timestamp = Get-Date -Format 'yyyyMMdd_HHmmss_fff'
$uniqueSuffix = [Guid]::NewGuid().ToString('N')
$fileStem = 'probe_AX_Strasse_ResourceId_{0}_{1}' -f $timestamp, $uniqueSuffix
$requestPath = Join-Path $PSScriptRoot ($fileStem + '.request.txt')
$headersPath = Join-Path $PSScriptRoot ($fileStem + '.headers.txt')
$responsePath = Join-Path $PSScriptRoot ($fileStem + '.response.xml')

$requestEvidence = @(
    'Method: GET'
    ('URL: ' + $requestUrl)
    'Body: (none; parameters are in the URL query string)'
    ('CreatedAtLocal: ' + [DateTimeOffset]::Now.ToString('o'))
) -join "`r`n"
Write-NewFileBytes -Path $requestPath -Bytes ([System.Text.UTF8Encoding]::new($false).GetBytes($requestEvidence))

$request = [System.Net.WebRequest]::Create($requestUrl)
$request.Method = 'GET'
$request.Accept = 'application/gml+xml; version=3.2, application/xml, text/xml'
$request.Timeout = 60000
$request.ReadWriteTimeout = 60000
$request.AllowAutoRedirect = $false

$response = $null
try {
    $response = [System.Net.HttpWebResponse]$request.GetResponse()
}
catch [System.Net.WebException] {
    if ($_.Exception.Response -is [System.Net.HttpWebResponse]) {
        $response = [System.Net.HttpWebResponse]$_.Exception.Response
    }
    else {
        Write-Error ('No HTTP response received. Request evidence: ' + $requestPath + '. ' + $_.Exception.Message)
        exit 2
    }
}

$responseStream = $response.GetResponseStream()
$responseBytes = [byte[]]@()
if ($responseStream) {
    try {
        $memoryStream = [System.IO.MemoryStream]::new()
        try {
            $responseStream.CopyTo($memoryStream)
            $responseBytes = $memoryStream.ToArray()
        }
        finally {
            $memoryStream.Dispose()
        }
    }
    finally {
        $responseStream.Dispose()
    }
}

$statusLine = 'HTTP/{0} {1} {2}' -f $response.ProtocolVersion, [int]$response.StatusCode, $response.StatusDescription
$headerLines = @($statusLine)
foreach ($headerName in $response.Headers.AllKeys) {
    $headerLines += ('{0}: {1}' -f $headerName, $response.Headers[$headerName])
}
Write-NewFileBytes -Path $headersPath -Bytes ([System.Text.UTF8Encoding]::new($false).GetBytes(($headerLines -join "`r`n") + "`r`n"))
Write-NewFileBytes -Path $responsePath -Bytes $responseBytes

$httpStatus = [int]$response.StatusCode
$response.Dispose()
Write-Host ('HTTP status: {0}' -f $httpStatus)
Write-Host ('Request evidence: {0}' -f $requestPath)
Write-Host ('HTTP headers: {0}' -f $headersPath)
Write-Host ('Raw response body: {0}' -f $responsePath)

$document = [System.Xml.XmlDocument]::new()
$document.XmlResolver = $null
$readerSettings = [System.Xml.XmlReaderSettings]::new()
$readerSettings.DtdProcessing = [System.Xml.DtdProcessing]::Ignore
$readerSettings.XmlResolver = $null
$bodyStream = [System.IO.MemoryStream]::new($responseBytes)
$xmlReader = [System.Xml.XmlReader]::Create($bodyStream, $readerSettings)
try {
    $document.Load($xmlReader)
}
catch {
    Write-Error ('Response body was saved unchanged but is not parseable XML: ' + $_.Exception.Message)
    exit 3
}
finally {
    $xmlReader.Dispose()
    $bodyStream.Dispose()
}

$root = $document.DocumentElement
if ($root.LocalName -eq 'ExceptionReport' -and $root.NamespaceURI -like 'http://www.opengis.net/ows/*') {
    $exceptions = $document.SelectNodes("//*[local-name()='Exception']")
    foreach ($exception in $exceptions) {
        $exceptionCode = $exception.GetAttribute('exceptionCode')
        $locator = $exception.GetAttribute('locator')
        $texts = $exception.SelectNodes("./*[local-name()='ExceptionText']")
        $messageText = (($texts | ForEach-Object { $_.InnerText.Trim() }) -join [Environment]::NewLine)
        Write-Host ('OWS Exception: exceptionCode={0}; locator={1}; message={2}' -f $exceptionCode, $locator, $messageText)
    }
    exit 4
}

if ($root.LocalName -eq 'ServiceExceptionReport') {
    $serviceExceptions = $document.SelectNodes("//*[local-name()='ServiceException']")
    if ($serviceExceptions.Count -eq 0) {
        Write-Host 'ServiceExceptionReport received without a ServiceException element.'
    }
    foreach ($serviceException in $serviceExceptions) {
        $serviceCode = $serviceException.GetAttribute('code')
        $serviceMessage = $serviceException.InnerText
        Write-Host ('ServiceException: code={0}; message={1}' -f $serviceCode, $serviceMessage)
    }
    exit 4
}

$isWfs20FeatureCollection = (
    $root.LocalName -eq 'FeatureCollection' -and
    $root.NamespaceURI -eq 'http://www.opengis.net/wfs/2.0'
)
if ($httpStatus -lt 200 -or $httpStatus -ge 300 -or -not $isWfs20FeatureCollection) {
    Write-Error ('Response is not a successful WFS 2.0 FeatureCollection. Root={0}; Namespace={1}; HTTP={2}' -f $root.LocalName, $root.NamespaceURI, $httpStatus)
    exit 5
}

$wfsNamespace = 'http://www.opengis.net/wfs/2.0'
$gmlNamespace = 'http://www.opengis.net/gml/3.2'
$members = $document.SelectNodes("/*[local-name()='FeatureCollection' and namespace-uri()='$wfsNamespace']/*[local-name()='member' and namespace-uri()='$wfsNamespace']")
Write-Host 'Valid WFS 2.0 FeatureCollection received.'
Write-Host ('numberReturned: {0}' -f $root.GetAttribute('numberReturned'))
Write-Host ('numberMatched: {0}' -f $root.GetAttribute('numberMatched'))
Write-Host ('Parsed wfs:member elements: {0}' -f $members.Count)

$featureTypes = @{}
$featureIndex = 0
foreach ($member in $members) {
    $features = @($member.ChildNodes | Where-Object { $_.NodeType -eq [System.Xml.XmlNodeType]::Element })
    foreach ($feature in $features) {
        $featureIndex++
        $typeName = '{0}:{1}' -f $feature.Prefix, $feature.LocalName
        if (-not $featureTypes.ContainsKey($typeName)) { $featureTypes[$typeName] = 0 }
        $featureTypes[$typeName]++

        $resourceId = $feature.GetAttribute('id', $gmlNamespace)
        $identifierNodes = $feature.SelectNodes("./*[local-name()='identifier' and namespace-uri()='$gmlNamespace']")
        $identifier = if ($identifierNodes.Count -gt 0) { $identifierNodes[0].InnerText.Trim() } else { '<not present>' }
        $matchesResourceId = $resourceId -ceq $ResourceId
        $matchesIdentifier = $identifier -ceq $expectedIdentifier

        Write-Host ('Feature {0} type: {1}' -f $featureIndex, $typeName)
        Write-Host ('  gml:id: {0}' -f $(if ($resourceId) { $resourceId } else { '<not present>' }))
        Write-Host ('  gml:identifier: {0}' -f $identifier)
        Write-Host ('  gml:id matches RESOURCEID: {0}' -f $matchesResourceId)
        Write-Host ('  gml:identifier matches expected URN {0}: {1}' -f $expectedIdentifier, $matchesIdentifier)
        foreach ($propertyName in @('name', 'widmung', 'strassenschluessel')) {
            $propertyTexts = Get-PropertyTexts -Feature $feature -LocalName $propertyName
            Write-Host ('  {0}: {1}' -f $propertyName, ($propertyTexts -join ' | '))
        }
    }
}

Write-Host 'Delivered feature types:'
if ($featureTypes.Count -eq 0) {
    Write-Host '  <none>'
}
else {
    foreach ($typeName in ($featureTypes.Keys | Sort-Object)) {
        Write-Host ('  {0}: {1}' -f $typeName, $featureTypes[$typeName])
    }
}
if ($members.Count -eq 0) {
    Write-Host ('No feature was returned for RESOURCEID={0}; no identity mapping is confirmed.' -f $ResourceId)
}
