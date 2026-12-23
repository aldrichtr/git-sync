@{
    #---------------------------------------------------------------------------
    # SECTION Module Info

    ModuleVersion = '0.1.0'
    Description = 'Synchronize a git repository'
    GUID = '01a2a481-7773-7b77-9617-afd85ff6fb02'
    # HelpInfoURI = ''

    # !SECTION Module Info
    #---------------------------------------------------------------------------

    #---------------------------------------------------------------------------
    # SECTION Module Components

    RootModule = 'GitSync.psm1'
    # ScriptsToProcess = @()
    # TypesToProcess = @()
    # FormatsToProcess = @()
    # NestedModules = @()
    # ModuleList = ''
    # FileList = @()

    # !SECTION Module Components
    #---------------------------------------------------------------------------

    #---------------------------------------------------------------------------
    # SECTION Public Interface

    # CmdletsToExport = @()
    FunctionsToExport = '*'
    VariablesToExport = '*'
    AliasesToExport = '*'
    # DSCResourcesToExport = @()
    # DefaultCommandPrefix = ''

    # !SECTION Public Interface
    #---------------------------------------------------------------------------

    #---------------------------------------------------------------------------
    # SECTION Requirements

    # CompatiblePSEditions = @()
    # PowerShellVersion = ''
    # PowershellHostName = ''
    # PowershellHostVersion = ''
    # RequiredModules = ''
    # RequiredAssemblies = ''
    # ProcessorArchitecture = ''
    # DotNetFrameworkVersion = ''
    # CLRVersion = ''

    # !SECTION Requirements
    #---------------------------------------------------------------------------

    #---------------------------------------------------------------------------
    # SECTION Author

    Author = 'aldrichtr'
    CompanyName = 'aldrichtr'
    Copyright = '(c) aldrichtr. All rights reserved.'

    # !SECTION Author
    #---------------------------------------------------------------------------

    PrivateData = @{
        PSData = @{
        #---------------------------------------------------------------------------
        # SECTION Project

        Tags = @()
        LicenseUri = ''
        ProjectUri = ''
        IconUri = ''
        PreRelease = ''
        RequireLicenseAcceptance = ''
        ExternalModuleDependencies = @()
        ReleaseNotes = ''

        # !SECTION Project
        #---------------------------------------------------------------------------

        } # end PSData
    } # end PrivateData
} # end hashtable
