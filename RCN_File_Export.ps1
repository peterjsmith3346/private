<#
Author: Kiev Glasscock, kiev.glasscock@illinois.gov
Date Created: 08/05/2024

Return Correction Notice (RCN) program to create zip folders containing .tif images and text files listing the 
images and barcode reads for the image scans.

How to run: Specifying environment as DEV and transfer locaiton as FAKE
P:\Documents\RCN_Project\RCN_BIT_WIT_File_Export_23_Error_Handling_Revisions.ps1 -Environment DEV -GentaxRegion FAKE -Type IIT

To perform local testing with the p drive environment, the folders will need to be manually constructed.
#>

[CmdletBinding(PositionalBinding = $false)]

Param (
    # Environment descriptor
    [Parameter(Mandatory = $true, Position = 0)]
    [Alias("env")]
    [ValidateSet("PROD", "TEST", "DEV", "P")]
    [System.String]
    $Environment = "DEV",

    # File transfer location
    [Parameter(Mandatory = $true, Position = 1)]
    [Alias("loc")]
    [ValidateSet("ILT", "ILS", "ILP", "RCN", "FAKE")]
    [System.String]
    $GentaxRegion = "FAKE",

    # Tax type
    [Parameter(Mandatory = $true, Position = 2)]
    [Alias("typ")]
    [ValidateSet("IIT", "BIT", "WIT", "STS")]
    [System.String]
    $Type = "STS"
)

# Create and format timestamp
$timestamp = (Get-Date).ToString("yyyyMMdd-HHmmss")

# Set variables based on environment
switch ($Environment) {
    "PROD" {
        $server = "REV084IGPID1MSV"
        $database = "ibmlFusionGT_PROD_Legout"
        $ImagingServerLocation = "\\rev084imgfsp1\QMDATA_Prod\OutputStaging\RCN\Staging"
        $logFilePath = "\\rev084imgfsp1\QMDATA_Prod\OutputStaging\RCN\Logs\Transcript_$timestamp.log"
        $zipLocation = "\\rev084imgfsp1\QMDATA_Prod\OutputStaging\RCN\Completed"
        $database1 = 'ibmlFusionGT_PROD_Reporting'
        $tableName = "TransactionLevel"
    }
    "TEST" {
        $server = "REV084IGTID1MSV"
        $database = "ibmlFusionGT_TEST_Legout"
        $ImagingServerLocation = "\\rev084imgfst1\QMDATA_Test\OutputStaging\RCN\Staging"
        $logFilePath = "\\rev084imgfst1\QMDATA_Test\OutputStaging\RCN\Logs\Transcript_$timestamp.log"
        $zipLocation = "\\rev084imgfst1\QMDATA_Testd\OutputStaging\RCN\Completed"
        $database1 = 'ibmlFusionGT_TEST_Reporting'
        $tableName = "TransactionLevel"
        $transciptLogPath = "\\rev084imgfst1\QMDATA_Test\OutputStaging\RCN\Logs\Development_Transcript_$timestamp.log"
    }
    "DEV" {
        $server = "REV084IGTID1MSV.iltest.illinois.gov"
        $database = "ibmlFusionGT_DEV_LegOut"
        $ImagingServerLocation = "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\Staging"
        $logFilePath = "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\Logs\Transcript_$timestamp.log"
        $zipLocation = "\\rev084imgfst1\QMDATA_Dev\OutputStaging\RCN\Completed"
        $database1 = 'ibmlFusionGT_DEV_Reporting'
        $tableName = "TransactionLevel"
        $transciptLogPath = "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\Logs\Development_Transcript_$timestamp.log"
    }
    "P" {
        $server = "REV084IGTID1MSV"
        $database = "ibmlFusionGT_DEV_LegOut"
        $ImagingServerLocation = "P:\Documents\RCN_Project\TestFolderPowerShell\Staging"
        $logFilePath = "P:\Documents\RCN_Project\Transcript\Transcript_$timestamp.log"
        $database1 = 'ibmlFusionGT_TEST_Reporting'
        $tableName = "TransactionLevel"
        $transciptLogPath = "P:\Documents\RCN_Project\Transcript\Transcript_$timestamp.log"
    }
    Default {
        Write-Error "Invalid environment specified. Valid values are: PROD, TEST, DEV"
        break
    }
}

# Set variables based on transfer location
switch ($GentaxRegion) {
    "ILT" { 
        $GentaxServerLocation = switch ($Type) {
            "IIT" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" {""}
                    "DEV" { "" }
                }
            }
            "BIT" { 
                switch ($Environmente) {
                    "PROD" { "" }
                    "TEST" { "" }
                    "DEV" { "" }
                }
            }
            "WIT" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" { "" }
                    "DEV" { "" }
                                       }
                  }
            "STS" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" { "" }
                    "DEV" { "" }
                                       }
                  }
            Default {
                Write-Error "Invalid tax type specidied for the environment."
                break
            }
        }
    }
    "ILS" { 
        $GentaxServerLocation = switch ($Type) {
            "IIT" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" {
                        "\\\\rev084imgfst.illinois.gov\DropIn\ILS\IN\temp\Misc\RCNIIT"
                        $zipLocation = "\\rev084imgfst1\QMDATA_Test\OutputStaging\RCN\Completed\IIT" 
                    }
                    "DEV" { "" }
                }
            }
            "BIT" { 
                switch ($Environmente) {
                    "PROD" { "" }
                    "TEST" { 
                        "\\\\rev084imgfst.illinois.gov\DropIn\ILS\IN\temp\Misc\TCOBIT"
                        $zipLocation = "\\rev084imgfst1\QMDATA_Test\OutputStaging\RCN\Completed\BIT" 
                    }
                    "DEV" { "" }
                }
            }
            "WIT" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" {"\\\\rev084imgfst.illinois.gov\DropIn\ILS\IN\temp\Misc\TCOWIT"
                            $zipLocation = "\\rev084imgfst1\QMDATA_Test\OutputStaging\RCN\Completed\WIT" }
                    "DEV" { "" }
                                      }
                  }
            "STS" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" {"\\\\rev084imgfst.illinois.gov\DropIn\ILS\IN\temp\Misc\TCOSTS"
                            $zipLocation = "\\rev084imgfst1\QMDATA_Test\OutputStaging\RCN\Completed\STS" }
                    "DEV" { "" }
                                      }
                  }
            Default {
                Write-Error "Invalid tax type specidied for the environment."
                break
            }
        }
    }
    "ILP" { 
        $GentaxServerLocation = switch ($Type) {
            "IIT" { 
                switch ($Environment) {
                    "PROD" {
                     "\\\\rev084imgfst.illinois.gov\Ops\ILP\In\1040YearEnd\Images\RCN"
                      $zipLocation = "\\rev084imgfsp1\QMDATA_PROD\OutputStaging\RCN\Completed\IIT"} 

                    "TEST" {""}
                    "DEV" { "" }
                }
            }
            "BIT" { 
                switch ($Environmente) {
                    "PROD" { 
                    "\\\\rev084imgfst.illinois.gov\Ops\ILP\In\1040YearEnd\Images\TCOBIT"
                      $zipLocation = "\\rev084imgfsp1\QMDATA_PROD\OutputStaging\RCN\Completed\BIT"  }
                    "TEST" { "" }
                    "DEV" { "" }
                }
            }
            "WIT" { 
                switch ($Environment) {
                    "PROD" { 
                    "\\\\rev084imgfst.illinois.gov\Ops\ILP\In\1040YearEnd\Images\TCOWIT"
                      $zipLocation = "\\rev084imgfsp1\QMDATA_PROD\OutputStaging\RCN\Completed\WIT"  } 
                    "TEST" { "" }
                    "DEV" { "" }
                }
            }
            "STS" { 
                switch ($Environment) {
                    "PROD" { 
                    "\\\\rev084imgfst.illinois.gov\Ops\ILP\In\1040YearEnd\Images\TCOSTS"
                      $zipLocation = "\\rev084imgfsp1\QMDATA_PROD\OutputStaging\RCN\Completed\STS"  } 
                    "TEST" { "" }
                    "DEV" { "" }
                }
            }
            Default {
                Write-Error "Invalid tax type specidied for the environment."
                break
            }
        }
    }
    "RCN" {
        $GentaxServerLocation = switch ($Type) {
            "IIT" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" {""}
                    "DEV" { "" }
                }
            }
            "BIT" { 
                switch ($Environmente) {
                    "PROD" { "" }
                    "TEST" { "" }
                    "DEV" { "" }
                }
            }
            "WIT" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" { "" }
                    "DEV" { "" }
                }
            }
            Default {
                Write-Error "Invalid tax type specidied for the environment."
                break
            }
        }
    }
    "FAKE" { 
        $GentaxServerLocation = switch ($Type) {
            "IIT" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" {
                        "\\REV084IMGfst1\QMDATA_Test\OutputStaging\RCN\FakeGentaxFileLocation\IIT" 
                        $zipLocation = "\\REV084IMGfst1\QMDATA_Test\OutputStaging\RCN\Completed\IIT"
                    }
                    "DEV" { 
                        "\\REV084IMGfst1.iltest.illinois.gov\QMDATA_Dev\GenTax\RCN\FakeGentaxFileLocation\IIT"
                        $zipLocation = "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\Completed\IIT"
                    }
                    "P" { 
                        "P:\Documents\RCN_Project\FakeServer\IIT" 
                        $zipLocation = "P:\Documents\RCN_Project\TestFolderPowerShell\Zipped\IIT"
                    }
                }
            }
            "BIT" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" { 
                        "\\REV084IMGfst1\QMDATA_Test\OutputStaging\RCN\FakeGentaxFileLocation\BIT" 
                        $zipLocation = "\\REV084IMGfst1\QMDATA_Test\OutputStaging\RCN\Completed\BIT"
                    }
                    "DEV" { 
                        "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\FakeGentaxFileLocation\BIT"
                        $zipLocation = "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\Completed\BIT"
                    }
                    "P" { 
                        "P:\Documents\RCN_Project\FakeServer\BIT" 
                        $zipLocation = "P:\Documents\RCN_Project\TestFolderPowerShell\Zipped\BIT"
                    }
                }
            }
            "WIT" { 
                switch ($Environemnt) {
                    "PROD" { "" }
                    "TEST" { 
                        "\\REV084IMGfst1\QMDATA_Test\OutputStaging\RCN\FakeGentaxFileLocation\WIT" 
                        $zipLocation = "\\REV084IMGfst1\QMDATA_Test\OutputStaging\RCN\Completed\WIT"
                    }
                    "DEV" { 
                        "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\FakeGentaxFileLocation\WIT"
                        $zipLocation = "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\Completed\WIT"
                    }
                    "P" { 
                        "P:\Documents\RCN_Project\FakeServer\WIT" 
                        $zipLocation = "P:\Documents\RCN_Project\TestFolderPowerShell\Zipped\WIT"
                    }
                }
            }
            "STS" { 
                switch ($Environment) {
                    "PROD" { "" }
                    "TEST" { 
                        "\\REV084IMGfst1\QMDATA_Test\OutputStaging\RCN\FakeGentaxFileLocation\STS" 
                        $zipLocation = "\\REV084IMGfst1\QMDATA_Test\OutputStaging\RCN\Completed\STS"
                    }
                    "DEV" { 
                        "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\FakeGentaxFileLocation\STS"
                        $zipLocation = "\\REV084IMGfst1\QMDATA_Dev\GenTax\RCN\Completed\STS"
                    }
                    "P" { 
                        "P:\Documents\RCN_Project\FakeServer\STS" 
                        $zipLocation = "P:\Documents\RCN_Project\TestFolderPowerShell\Zipped\STS"
                    }
                }
            }
            Default {
                Write-Error "Invalid tax type specified for the environment."
                break
            }
        }
    }
    Default {
        Write-Error "Invalid Gentax region specified. Valid values are: ILT, ILS, RCN, FAKE"
        break
    }
}

# Select the tax type
switch ($Type) {
    "IIT" {
        $jobId1 = 50
        $jobId2 = 60
    }
    "BIT" {
        $jobId1 = 51
        $jobId2 = 61
    }
    "WIT" {
        $jobId1 = 52
        $jobId2 = 62
    }
    "STS" {
        $jobId1 = 53
        $jobId2 = 63
    }
    Default {
        Write-Error "Invalid tax type specidied. Valid values are: IIT, BIT, WIT, STS"
        break
    }
}

# Modify the log file name to include the tax type by string replacement
$logFilePathWithType = $logFilePath -replace '\.log$', "_$Type.log"

# Start Log
Start-Transcript -Path $logFilePathWithType

# Initialize error log variable array
$errorList = @()

# Formatting the transaction number to always be two characters
function Format-Transaction($Transaction) {
    return "{0:D2}" -f [int]$Transaction
}

# Function to print the DataTable to the console with proper alignment
function outputDataTable {
    param($dataTable)

    # Calculate column widths for alignment
    $columnWidths = @{}
    foreach ($column in $dataTable.Columns) {
        $maxWidth = ($dataTable.Rows | ForEach-Object { $_[$column.ColumnName].ToString().Length } | Measure-Object -Maximum).Maximum
        $columnWidths[$column.ColumnName] = [math]::Max($maxWidth, $column.ColumnName.Length)
    }

    # Print column headers with spacing
    $header = ($dataTable.Columns | ForEach-Object {
        $columnWidth = $columnWidths[$_.ColumnName]
        $_.ColumnName.PadRight($columnWidth)
    }) -join " "
    Write-Host $header

    # Print rows with each column data padded to align under headers
    foreach ($row in $dataTable.Rows) {
        $rowData = ($dataTable.Columns | ForEach-Object {
            $columnWidth = $columnWidths[$_.ColumnName]
            $row[$_.ColumnName].ToString().PadRight($columnWidth)
        }) -join " "
        Write-Host $rowData
    }
}

# SQL query variable
$query = @"
SELECT jobID,
bat.BatchID,
batchName,
BatchDirectory AS Imagedir, 
ImgPath AS ScanImageFile,
LEFT(FORMAT(bat.datecreated, 'yyyy'), 2) + SUBSTRING(bat.BatchName, 1, 5) + img.ImgPath AS GTFileName,
concat(SUBSTRING(ImgPath, 2, 7), SUBSTRING(ImgPath, 1, 1)) AS Image_order,
--ISNULL(coalesce(replicate('0', 16 - len(bar.bardata)), '') + bar.bardata,'0000000000000000') AS BarData,
ISNULL(
    CASE
        WHEN CHARINDEX(',', bar.BarData) > 0 THEN
            (
                SELECT TOP 1 REPLICATE('0', 16 - LEN(value)) + value
                FROM (
                    SELECT value, ROW_NUMBER() OVER (ORDER BY CASE 
                        WHEN value LIKE 'CN%' THEN 1
                        WHEN value IN ('31313131', '32323232') THEN 2
                        ELSE 3
                    END) AS RankedValues
                    FROM STRING_SPLIT(bar.BarData, ',')
                ) AS PriorityValues
                WHERE RankedValues = 1
            )
        ELSE
            COALESCE(REPLICATE('0', 16 - LEN(bar.BarData)), '') + bar.BarData
    END,
    '0000000000000000'
) AS BarData,
format(bat.datecreated, 'yyyy-MM-dd hh:mm:ss' ) AS scandate,
ScannerID

FROM [$database].[dbo].imgtable img
JOIN [$database].[dbo].batchtable bat ON bat.BatchID = img.BatchID
LEFT JOIN [$database].[dbo].BarcodeTable bar ON Bar.BatchID = bat.BatchID AND img.docid = bar.docid AND img.Camera + 1 = bar.ReadNum
LEFT JOIN [$database].[dbo].[Docnetics_IBR] IBR ON IBR.BatchID = bar.BatchID AND IBR.docid = bar.docid AND ibr.camera + 1 = bar.ReadNum

WHERE bat.STATUS = 100 AND img.ImgPath LIKE '%.tif' AND (JobID = $JobId1 OR JobID = $JobId2)

ORDER BY batchname, Image_order
"@

# Display the query
Write-Host $query

# Create SQL database connection and execute query to obtain batch information that is saved to the DataTable
try {
    # Create the SQL Server and Database connection
    $connection = New-Object System.Data.SqlClient.SqlConnection
    $connection.ConnectionString = "Server=$server;Database=$database;Integrated Security=True"
    # Create the SQL command and associate with $connection and $query
    $command = $connection.CreateCommand()
    $command.CommandText = $query
    # Open SQL connection
    $connection.Open()

    # Execute the SQL query and store the results in the DataTable
    $dataTable = New-Object System.Data.DataTable
    $reader = $command.ExecuteReader()
    $dataTable.Load($reader)

    # Close SQL connection
    $connection.Close()
}
catch {
    $errorMessage = "An error occurred with the initial SQL Database connection : $_"
    $errorList += $errorMessage
    Write-Error $errorMessage
}

# Check if the DataTable is null or empty
if ($null -eq $dataTable -or $dataTable.Rows.Count -eq 0) {
    Write-Host "====================="
    Write-Host "No data found"
    Write-Host "====================="
}
else {
    # Function to output the DataTable
    outputDataTable -dataTable $dataTable

#try {
# PowerShell GET request
#$url = "https://gentaxstaging.illinois.gov/ILS/WebServises/ImagingLetter/retrieveLetter/?Letterid=CNXXXX72X*"
#$response = Invoke-WebRequest -Uri $url -Method GET

# Output the response content
#$response.Content
# returned values are letterid, processable, accounttype

  
#}
#catch {
 #   Write-Host "An error occurred:" -ForegroundColor Red
  #  Write-Host $_.Exception.Message
#}
#finally {
#    Write-Host "Cleanup actions (if any) go here."
#}


    # Load the System.Drawing classes and methods
    [System.Reflection.Assembly]::Load("System.Drawing, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b03f5f7f11d50a3a")

    # Get unique batch names
    $uniqueBatchNames = $dataTable | Select-Object -ExpandProperty 'batchName' -Unique

    # Create the DataTable and define columns
    $dataTypes = @([int], [string], [int], [string], [int], [int], [int], [int], [int], [string], [string], [string])
    $columnNames = @("BatchID", "BatchName", "TransactionID", "ScanDate", "ScannerID", "JobID", "TotalPagesScanned", "TotalNonDocuments", "TotalDocuments", "WasPage1BarcodeRead", "BarcodeForTransaction", "ErrorMessage")
    $updateDataTable = New-Object System.Data.DataTable
    for ($i = 0; $i -lt $columnNames.Length; $i++) {
        $updateDataTable.Columns.Add($columnNames[$i], $dataTypes[$i]) | Out-Null
    }

    foreach ($batchName in $uniqueBatchNames) {
        $filteredDataTable = $dataTable | Where-Object { $_.'batchName' -eq $batchName }

        $firstRow = $filteredDataTable[0]
        $location = $firstRow.'Imagedir'

        # Create a new folder and name it the batch name
        try {
            $batchFolderPath = Join-Path -Path $ImagingServerLocation -ChildPath $batchName
            New-Item -ItemType Directory -Path $batchFolderPath -Force | Out-Null
        }
        catch {
            $errorMessage = "An error occurred creating batch folder ${batchFolderPath}:$_"
            $errorList += $errorMessage
            Write-Error $errorMessage
        }
        
        # Create and name an empty text file within the batch folder
        try {
            $textFilePath = Join-Path -Path $batchFolderPath -ChildPath "IDORRCNImg$batchName.txt"
        }
        catch {
            $errorMessage = "An error occurred creating textfile ${textFilePath}:$_"
            $errorList += $errorMessage
            Write-Error $errorMessage
        }

        # Create a new folder for temporary images
        try {
            $tempImagesPath = Join-Path -Path $batchFolderPath -ChildPath "temporaryImages"
            New-Item -ItemType Directory -Path $tempImagesPath -Force | Out-Null
        }
        catch {
            $errorMessage = "An error occurred creating temporary image folder ${$tempImagesPath}:$_"
            $errorList += $errorMessage
            Write-Error $errorMessage
        }

        try {
            # Initialize transaction variables
            $Transaction = 1
            $imageList = New-Object System.Collections.ArrayList
            $BarDataOccured = $false
            $nullValue = '0000000000000000'
            $pageSeparator1 = '0000000031313131'
            $pageSeparator2 = '0000000032323232'
            $firstBarcodeCaptured = $false

            foreach ($row in $filteredDataTable) {
                $imageName = $row.'ScanImageFile'
                $newImageName = $row.'GTFileName'
                $barData = $row.'BarData'
                $scandate = $row.'Scandate'
                $batName = $row.'batchName'
                $scannerID = $row.'ScannerID'
                $twoDigitYear = $row.'GTFileName'.Substring(0, 2)

                if ($barData -ne $pageSeparator1 -and $barData -ne $pageSeparator2) {
                    $imagePath = Join-Path -Path $location -ChildPath $imageName
                    $newImagePath = Join-Path -Path $tempImagesPath -ChildPath $newImageName
                    Copy-Item -Path $imagePath -Destination $newImagePath
                    $imageList.Add($newImagePath) | Out-Null

                    if ($barData -ne $nullValue -and $barData -ne $pageSeparator1 -and $barData -ne $pageSeparator2 -and ($barData.Substring(0, 2) -eq ("CN")) -and -not $firstBarcodeCaptured) {
                        $TransBarcode = $barData
                        $BarDataOccured = $true
                        $firstBarcodeCaptured = $true
                    }
                }
                else {

                    # Create Multi-Page TIFF
                    $combinedTifPath = Join-Path -Path $batchFolderPath -ChildPath ("$twoDigitYear$batName" + $scannerID.Trim() + (Format-Transaction $Transaction) + ".tif")
                    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/tiff" }
                    $encoderParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
                    $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::SaveFlag, [long]([System.Drawing.Imaging.EncoderValue]::MultiFrame))


                    foreach ($imagePath in $imageList) {
                    Write-Host "Attempting to load image from: $imagePath"
                    }

                    try {
                        # Load the first image
                        $firstImage = [System.Drawing.Image]::FromFile($imageList[0])
                        $firstImage.Save($combinedTifPath, $codec, $encoderParams)

                        # Add the rest of the images to the base file
                        for ($i = 1; $i -lt $imageList.Count; $i++) {
                            $img = [System.Drawing.Image]::FromFile($imageList[$i])
                            $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::SaveFlag, [long]([System.Drawing.Imaging.EncoderValue]::FrameDimensionPage))
                            $firstImage.SaveAdd($img, $encoderParams)
                            # Dispose of the image
                            $img.Dispose()
                        }

                        $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::SaveFlag, [long]([System.Drawing.Imaging.EncoderValue]::Flush))

                        $firstImage.SaveAdd($encoderParams)

                        Write-Host "Multi-page TIFF created at $combinedTifPath"

                    }
                    catch {
                        $errorMessage =  "An error occurred while creating the multi-page TIFF: $_"
                        $errorList += $errorMessage
                        Write-Error $errorMessage
                    }
                    finally {
                        # Free resources
                        if ($firstImage) {
                            $firstImage.Dispose()
                        }
                    }

                    # Add to text file
                    if ($BarDataOccured) {
                        $textLine = "$TransBarcode,$scandate,$twoDigitYear$batName" + $scannerID.Trim() + (Format-Transaction $Transaction) + ".tif"
                    }
                    else {
                        $textLine = "$nullValue,$scandate,$twoDigitYear$batName" + $scannerID.Trim() + (Format-Transaction $Transaction) + ".tif"
                    }

                    Add-Content -Path $textFilePath -Value $textLine

                    # Batch information
                    Write-Host "BarData:" $BarData
                    if ($BarDataOccured) {
                    Write-Host "TransBarcode:" $Transbarcode
                    } else {
                    Write-Host "TransactionBarcode:" $nullValue
                    }
                    Write-Host "TextLine:" $textLine

                    # Clear transaction-specific variables
                    $imageList.Clear()
                    $BarDataOccured = $false
                    $firstBarcodeCaptured = $false
                    $Transaction++
                }
            }

            # Check if there are remaining images in $imageList and treat as a transaction
            if ($imageList.Count -gt 0) {

                # Create Multi-Page TIFF
                $combinedTifPath = Join-Path -Path $batchFolderPath -ChildPath ("$twoDigitYear$batName" + $scannerID.Trim() + (Format-Transaction $Transaction) + ".tif")
                $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/tiff" }
                $encoderParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
                $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::SaveFlag, [long]([System.Drawing.Imaging.EncoderValue]::MultiFrame))

                try {
                    # Load the first image
                    $firstImage = [System.Drawing.Image]::FromFile($imageList[0])
                    $firstImage.Save($combinedTifPath, $codec, $encoderParams)

                    # Add the rest of the images to the base file
                    for ($i = 1; $i -lt $imageList.Count; $i++) {
                        $img = [System.Drawing.Image]::FromFile($imageList[$i])
                        $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::SaveFlag, [long]([System.Drawing.Imaging.EncoderValue]::FrameDimensionPage))
                        $firstImage.SaveAdd($img, $encoderParams)
                        # Dispose of the image
                        $img.Dispose()
                    }

                    $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::SaveFlag, [long]([System.Drawing.Imaging.EncoderValue]::Flush))

                    $firstImage.SaveAdd($encoderParams)

                    Write-Host "Multi-page TIFF created at $combinedTifPath"

                }
                catch {
                    $errorMessage =  "An error occurred while creating the multi-page TIFF: $_"
                    $errorList += $errorMessage
                    Write-Error $errorMessage
                }
                finally {
                    # Free resources
                    if ($firstImage) {
                        $firstImage.Dispose()
                    }
                }

                # Add to text file
                if ($BarDataOccured) {
                    $textLine = "$TransBarcode,$scandate,$twoDigitYear$batName" + $scannerID.Trim() + (Format-Transaction $Transaction) + ".tif"
                }
                else {
                    $textLine = "$nullValue,$scandate,$twoDigitYear$batName" + $scannerID.Trim() + (Format-Transaction $Transaction) + ".tif"
                }

                Add-Content -Path $textFilePath -Value $textLine

                # Batch information
                Write-Host "BarData:" $BarData
                if ($BarDataOccured) {
                Write-Host "TransBarcode:" $Transbarcode
                } else {
                Write-Host "TransactionBarcode:" $nullValue
                }
                Write-Host "TextLine:" $textLine

                # Clear transaction-specific variables
                $imageList.Clear()
                $TransBarcode = $nullValue
                $BarDataOccured = $false
                $Transaction++
            }
        }
        catch {
            $errorMessage = "An error occurred during .tif creation: $_"
            $errorList += $errorMessage
            Write-Error $errorMessage
        }

        # Remove individual .tif images
        try {
            Remove-Item -Path $tempImagesPath -Force -Recurse
            Write-Host "Individual .tif image successfully removed"
        }
        catch {
            $errorMessage = "An error occurred removing individual .if images: $_"
            $errorList += $errorMessage
            Write-Error $errorMessage
        }

        # Zip the exported data and images for this batch
        try {
            $zipFilePath = Join-Path -Path $zipLocation -ChildPath "$batchName.zip"
            Compress-Archive -Path $batchFolderPath\* -DestinationPath $zipFilePath -Force
            Write-Host "Batch data and images were successfully zipped"
        }
        catch {
            $errorMessage = "An error occurred removing batch data and images: $_"
            $errorList += $errorMessage
            Write-Error $errorMessage
        }

        # Remove unzipped batch folders
        try {
            Remove-Item -Path $batchFolderPath -Force -Recurse
            Write-Host "Unzipped batch folders were successfully removed"
        }
        catch {
            $errorMessage =  "An error occurred removing unzipped batch folders: $_"
            $errorList += $errorMessage
            Write-Error $errorMessage
        }

        # Copy zipped files to the server location
        try {
            Copy-Item -Path $zipFilePath -Destination $GentaxServerLocation
            Write-Host "Zipped batch $batchName exported to $GentaxServerLocation"
        }
        catch {
            $errorMessage = "An error occurred copying zipped files to ${GentaxServerLocation}: $_"
            $errorList += $errorMessage
            Write-Error $errorMessage
        }
        # Output the table
         outputDataTable -dataTable $updateDataTable
    }
    # Encapsulating the batch numbers in single quotes
    $modifiedUniqueBatches = $uniqueBatchNames | ForEach-Object { "'$_'" }
    # Create comma separated lists
    $modifiedCSV = $($modifiedUniqueBatches -join ",")

    
        # SQL query to update the batchtable status column
    if ($modifiedCSV -ne "") {
        $updateTableQuery = @"

BEGIN TRANSACTION;

UPDATE [$database].[dbo].[batchtable]
SET [Status] = 103, StatusText = 'Gentax File has been Built'
WHERE BatchName IN ($modifiedCSV)

COMMIT TRANSACTION;

"@

            # Display the query
            Write-Host $updateTableQuery

            # Create SQL database connection and execute query to update batchtable status
            try {
                # Create the SQL command and associate with $connection and $query
                $command = $connection.CreateCommand()
                $command.CommandText = $updateTableQuery
                # Open SQL connection
                $connection.Open()

                # Execute the SQL query
                $reader = $command.ExecuteNonQuery()

                # Close SQL connection
                $connection.Close()
            }
            catch {
                $errorMessage = "An error occurred with the final SQL Database connection : $_"
                $errorList += $errorMessage
                Write-Error $errorMessage
            }
        }
        else {
            Write-Host "====================="
            Write-Host "No data to update"
            Write-Host "====================="
        }
}
# Function to output the DataTable
outputDataTable -dataTable $dataTable

# Define SQL table data types
$dataTypes = @([int], [string], [int], [string], [int], [int], [int], [int], [int], [string], [string], [string])
# Define PowerShell data table names and SQL table names to be mapped
$columnNames = @("BatchID", "BatchName", "TransactionID", "ScanDate", "ScannerID", "JobID", "TotalPagesScanned", "TotalNonDocuments", "TotalDocuments", "WasPage1BarcodeRead", "BarcodeForTransaction", "ErrorMessage")
$SQLColumnNames = @("BatchID", "Batchname", "TransactionID", "ScanDate", "Scannerid", "Jobid", "TotalPagesScanned", "TotalNonDocuments", "TotalDocuments", "WasPage1BarcodeRead", "BarcodeForTransaction", "ErrorMessage")

$updateDataTable = New-Object System.Data.DataTable
for ($i = 0; $i -lt $columnNames.Length; $i++) {
    $updateDataTable.Columns.Add($columnNames[$i], $dataTypes[$i]) | Out-Null
}

# Check for errors before processing
if ($errorList.Count -eq 0) {
    
    $currentBatchName = $null
    $captureNextBarcodeAsTransactionStart = $false
    $transactionCounter = 0
    $newRow = $null

    foreach ($row in $DataTable) {
        if ($currentBatchName -ne $row.batchName) {
            $currentBatchName = $row.batchName
            $transactionCounter = 0
            # Start capturing from the first entry of the batch
            $captureNextBarcodeAsTransactionStart = $true
        }

        if ($captureNextBarcodeAsTransactionStart) {
            if ($newRow) {
                # Add the completed transaction row
                $updateDataTable.Rows.Add($newRow)
            }
            $transactionCounter += 1
            $newRow = $updateDataTable.NewRow()
            $newRow["BatchID"] = $row.BatchID
            $newRow["BatchName"] = $row.batchName
            $newRow["TransactionID"] = $transactionCounter
            $newRow["ScanDate"] = $row.scandate
            $newRow["ScannerID"] = $row.ScannerID
            $newRow["JobID"] = $row.jobID
            $newRow["TotalPagesScanned"] = 0
            $newRow["TotalNonDocuments"] = 0
            $newRow["TotalDocuments"] = 0
            $newRow["WasPage1BarcodeRead"] = if ($row.BarData -like "CN*") { "Y" } else { "N" }
            $newRow["BarcodeForTransaction"] = $row.BarData
            # Currently this row will now update as the overarching loop detects
            $newRow["ErrorMessage"] = if ([string]::IsNullOrWhiteSpace($row["ErrorList"])) { "" } else { $row["ErrorMessage"] }
                # Reset after capturing
            $captureNextBarcodeAsTransactionStart = $false
        } elseif ($row.BarData -match '0000000031313131' -or $row.BarData -match '0000000032323232') {
            # Trigger the barcode capture for the next row value after the separator
            $captureNextBarcodeAsTransactionStart = $true
            # Incremeent total pages and total non-documents if page separator
            $newRow["TotalNonDocuments"]++
            $newRow["TotalPagesScanned"]++
        }
        
        # If not a new row or transaction, then increment pages scanned and total douments
        if ($newRow -and !$captureNextBarcodeAsTransactionStart) {
            $newRow["TotalDocuments"]++
            $newRow["TotalPagesScanned"]++
        }   
    }

    # Check if the last row should be added
    if ($newRow) {
        $updateDataTable.Rows.Add($newRow)
    }

} else {
    Write-Warning "Error list not empty, processing halted."
    # If there are errors, output each one
    $errorList | ForEach-Object {
    Write-Host "Collected error: $_"
    }

    $testDate = (Get-Date).ToString("yyyy-MM-dd")
    Write-Host $testDate

    #batchid date no day???
    $newRow = $updateDataTable.NewRow()
    $newRow["BatchID"] = (Get-Date).ToString("yyyyMMDDHHmm")
    $newRow["BatchName"] = "Non-Batch Error"
    $newRow["TransactionID"] = 11
    $newRow["ScanDate"] = (Get-Date).ToString("yyyy-MM-dd")
    $newRow["ScannerID"] = 0
    $newRow["JobID"] = 0
    $newRow["TotalPagesScanned"] = 0
    $newRow["TotalNonDocuments"] = 0
    $newRow["TotalDocuments"] = 0
    $newRow["WasPage1BarcodeRead"] = "N"
    $newRow["BarcodeForTransaction"] = "Empty"
    $newRow["ErrorMessage"] = $errorList -join "; "

    $updateDataTable.Rows.Add($newRow)
}

outputDataTable -dataTable $updateDataTable
try {
    # Create and open the SQL Server database connection
    $connection = New-Object System.Data.SqlClient.SqlConnection "Server=$server;Database=$database1;Integrated Security=True"
    $connection.Open()

    # Initialize SqlBulkCopy
    $bulkCopy = New-Object System.Data.SqlClient.SqlBulkCopy($connection)
    $bulkCopy.DestinationTableName = $tableName
    $bulkCopy.BulkCopyTimeout = 0

    # Set up column mappings if the DataTable columns and SQL table columns don't match
    for ($i = 0; $i -lt $updateDataTable.Columns.Count; $i++) {
        $dataTableColumnName = $updateDataTable.Columns[$i].ColumnName
        $sqlColumnName = $SQLColumnNames[$i]
        $bulkCopy.ColumnMappings.Add($dataTableColumnName, $SQLColumnName) | Out-Null
    }

    # Execute the bulk copy from the DataTable to the SQL table
    $bulkCopy.WriteToServer($updateDataTable)

    # Success message
    Write-Host "Data has been successfully imported to SQL Server table $tableName."
}
catch {
    # Return SQL database error
    $errorMessage =  "An error occurred writing the data back to the SQL Server table $tableName : $_.Exception.Message"
    $errorList += $errorMessage
    Write-Error $errorMessage
}
finally {
    # Release resources
    $bulkCopy.Close()
    $connection.Close()
}

# Stop the transcript
Write-Host "====================="
$transcriptOutput = Stop-Transcript
Write-Host $transcriptOutput
Write-Host "====================="

# Start Log
Start-Transcript -Path $transciptLogPath

# heck if the CredentialManager module is installed and import it if necessary.
if (-not (Get-Module -ListAvailable -Name CredentialManager)) {
    Write-Host "Installing CredentialManager module"
    #Install-Module -Name CredentialManager -Force
}

# Import the CredentialManager module
if (-not (Get-Module -Name CredentialManager)) {
    Write-Host "Importing CredentialManager module"
    #Import-Module CredentialManager
}

# Function to retrieve stored credentials function, Get-StoredCredential
# If credential manager is not installed: Install-Module -Name CredentialManager -Force Import-Module CredentialManager
function Get-StoredCredential {
    param ([string]$Target)

    try {
        Write-Host "Attempting to load stored credentials for target: $Target"
        $cred = [CredentialManager]::GetCredential($Target)
        if ($null -ne $cred) {
            Write-Host "Converting stored credentials to PSCredential."
            $securePassword = ConvertTo-SecureString $cred.Password -AsPlainText -Force
            $credential = New-Object -TypeName PSCredential -ArgumentList $cred.UserName, $securePassword
            return $credential
        } else {
            Write-Host "No stored credentials found for $Target."
            return $null
        }
    } catch {
        Write-Host "There was an issue loading the stored credentials."
        return $null
    }
}

# Send automated email
# Set TLS 1.2 as the security protocol
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# https://support.microsoft.com/en-us/office/pop-imap-and-smtp-settings-for-outlook-com-d088b986-291d-42b8-9564-9c414e2aa040
$smtpServer = "smtpr.illinois.gov"

# Retrieve the stored credentials
$credential = Get-StoredCredential -Target "SMTP_Credentials"

# Shorten transcript locaiton information to only output the path
$trimmedTranscriptOutput = $transcriptOutput.Substring(34)

# Splatting the parameters
$emailParams = @{
    From = "RCN_Monitoring  noreply@illinois.gov"
    To = "peter.j.smith@illinois.gov" 
    #CC = # "REV.Imaging.Support@illinois.gov"
    Subject = "Service Account Email Test for RCN"
    Body = $body1
    BodyAsHtml = $true
    SmtpServer = $smtpServer
    Credential = $credential
    UseSsl = $true
}

# Error email
if ($errorList.Count -gt 0) {
    $body1 = "An error has occurred during the RCN process.<br><br>"
    $body1 += "Error Message: $($errorList -join '<br>')<br>"
    $body1 += "Transcript Location: <a href='$trimmedTranscriptOutput'>$trimmedTranscriptOutput</a><br>"

    # Update email parameters
    $emailParams.Body = $body1

    # Send the email using splatting
    Send-MailMessage @emailParams
    Write-Host "Error message email successfully sent"
    Write-Host "====================="
} 
# Success email
elseif ($uniqueBatchnames.Count -gt 0) {
    # Get unique transaction count
    $uniqueTransactionCount = ($updateDataTable | Select-Object -ExpandProperty 'TransactionID' -Unique).count

    if( $uniqueBatchnames.Count -gt 1) {
        $locationText = "Locations"
    } else {
        $locationText  = "Location"
    }

    $body2 = "RCN process was a success.<br><br>"
    $body2 += "Number of Batches: $($uniqueBatchnames.Count)<br>"
    $body2 += "Number of Transactions: $uniqueTransactionCount<br>"
    $body2 += "File ${locationText}:<br>"
    # Append each batch to separate link
    foreach ($batchName in $uniqueBatchNames) {
        $fullLink = $GentaxServerLocation +"\"+ $batchName +".zip"
        $body2 += "<a href='$fullLink'>$fullLink</a><br>"
    }

    # Update email parameters
    $emailParams.Body = $body2

    # Send the email using splatting
    Send-MailMessage @emailParams
    Write-Host "Success message email successfully sent"
    Write-Host "====================="
} else {
    $body3 = "No files were processed during the RCN script execution.<br><br>"
    $body3 += "Transcript Location: <a href='$trimmedTranscriptOutput'>$trimmedTranscriptOutput</a><br>"

    # Update email parameters
    $emailParams.Body = $body3

    # Send the email using splatting
    Send-MailMessage @emailParams
    Write-Host "No files generated message email sent"
    Write-Host "====================="
}

# Stop the transcript
Write-Host "====================="
$transciptLogPathOutput = Stop-Transcript
Write-Host $transciptLogPathOutput
Write-Host "====================="