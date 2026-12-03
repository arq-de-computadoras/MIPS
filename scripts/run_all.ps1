<#
.SYNOPSIS
    Compila y ejecuta los testbenches del proyecto MIPS con Icarus Verilog.

.DESCRIPTION
    Equivalente en PowerShell de scripts/run_all.sh. Se ubica solo en la raíz del
    repositorio (las rutas mem/*.hex son relativas a la raíz), compila cada
    testbench con iverilog, lo simula con vvp y evalúa la salida.
    Código de salida: 0 si todo pasó, 1 si algún testbench falló o no compiló.

.PARAMETER Test
    Nombre del testbench a correr (ver -List). Por defecto: all.

.PARAMETER Wave
    Abre GTKWave con las formas de onda del testbench indicado.

.PARAMETER List
    Lista los testbenches registrados y termina.

.EXAMPLE
    .\scripts\run_all.ps1
.EXAMPLE
    .\scripts\run_all.ps1 next_pc_logic
.EXAMPLE
    .\scripts\run_all.ps1 pc_imem -Wave
#>

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Test = "all",
    [switch]$Wave,
    [switch]$List
)

$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

$Build = "build"
New-Item -ItemType Directory -Force -Path $Build | Out-Null

# ------------------------------------------------------------------
# Registro de testbenches. Agregar aquí cada testbench nuevo.
# Si falta algún archivo, se omite (SKIP).
# ------------------------------------------------------------------
# Fuentes de las pruebas que usan el testbench base: todo src/ más tb/tb_base.v
$TopSrcs = @(Get-ChildItem src/*.v | ForEach-Object { "src/$($_.Name)" }) + @("tb/tb_base.v")

$Tests = @(
    @{ Name = "pc_imem";       Tb = "tb/tb_pc_imem.v";       Src = @("src/pc.v", "src/instruction_memory.v") },
    @{ Name = "next_pc_logic"; Tb = "tb/tb_next_pc_logic.v"; Src = @("src/next_pc_logic.v") },
    @{ Name = "control_unit";  Tb = "tb/tb_control_unit.v";  Src = @("src/control_unit.v") },
    @{ Name = "data_memory";   Tb = "tb/tb_data_memory.v";   Src = @("src/data_memory.v") },
    @{ Name = "control_dmem";  Tb = "tb/tb_control_dmem.v";  Src = @("src/control_unit.v", "src/data_memory.v") },
    @{ Name = "alu";           Tb = "tb/tb_alu.v";           Src = @("src/alu.v") },
    @{ Name = "alu_control";   Tb = "tb/tb_alu_control.v";   Src = @("src/alu_control.v") },
    @{ Name = "alu_path";      Tb = "tb/tb_alu_path.v";      Src = @("src/control_unit.v", "src/alu_control.v", "src/alu.v") },
    @{ Name = "register_file"; Tb = "tb/tb_register_file.v"; Src = @("src/register_file.v") },
    @{ Name = "sign_ext";      Tb = "tb/tb_sign_ext.v";      Src = @("src/sign_ext.v") },
    @{ Name = "mux2";          Tb = "tb/tb_mux2.v";          Src = @("src/mux2.v") },
    @{ Name = "exec_path";     Tb = "tb/tb_exec_path.v";     Src = @("src/control_unit.v", "src/register_file.v", "src/sign_ext.v", "src/mux2.v", "src/alu_control.v", "src/alu.v", "src/data_memory.v") },
    @{ Name = "mips_top";      Tb = "tb/tb_mips_top.v";      Src = @(Get-ChildItem src/*.v | ForEach-Object { "src/$($_.Name)" }) },
    @{ Name = "ejemplo_base";  Tb = "tb/tb_ejemplo_base.v";  Src = $TopSrcs },
<<<<<<< HEAD
    @{ Name = "humo";          Tb = "tb/tb_humo.v";          Src = $TopSrcs },
    @{ Name = "addsub";        Tb = "tb/tb_addsub.v";        Src = $TopSrcs },
    @{ Name = "andor";         Tb = "tb/tb_andor.v";         Src = $TopSrcs },
    @{ Name = "slt";           Tb = "tb/tb_slt.v";           Src = $TopSrcs },
    @{ Name = "j";             Tb = "tb/tb_j.v";             Src = $TopSrcs }
=======
    @{ Name = "addi_slti";     Tb = "tb/tb_addi_slti.v";     Src = $TopSrcs },
    @{ Name = "andi_ori";      Tb = "tb/tb_andi_ori.v";      Src = $TopSrcs },
    @{ Name = "lw_sw";         Tb = "tb/tb_lw_sw.v";         Src = $TopSrcs },
    @{ Name = "beq";           Tb = "tb/tb_beq.v";           Src = $TopSrcs }
>>>>>>> origin/main
)

function Show-Tests {
    Write-Host "Testbenches registrados:"
    foreach ($t in $Tests) {
        "  {0,-16} {1}  (fuentes: {2})" -f $t.Name, $t.Tb, ($t.Src -join " ")
    }
}

if ($List) { Show-Tests; exit 0 }

if ($Wave -and $Test -eq "all") {
    Write-Host "-Wave requiere indicar un testbench concreto (ver -List)." -ForegroundColor Yellow
    exit 1
}

# ------------------------------------------------------------------
# Dependencias
# ------------------------------------------------------------------
foreach ($tool in @("iverilog", "vvp")) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        Write-Host "Falta '$tool'. Instala Icarus Verilog y agrégalo al PATH." -ForegroundColor Red
        Write-Host "  Linux (Arch/CachyOS): sudo pacman -S iverilog gtkwave"
        Write-Host "  Windows: instalador de Icarus Verilog o MSYS2 (ver README)."
        exit 1
    }
}
Write-Host ((& iverilog -V 2>&1 | Select-Object -First 1) -as [string]) -ForegroundColor Cyan
Write-Host "Raíz del proyecto: $Root`n"

$script:Passed = 0
$script:Failed = 0
$script:Skipped = 0

# ------------------------------------------------------------------
# Ejecuta un testbench: compila, simula y evalúa la salida
# ------------------------------------------------------------------
function Invoke-Test($t) {
    $missing = $null
    foreach ($f in ($t.Src + $t.Tb)) {
        if (-not (Test-Path $f)) { $missing = $f; break }
    }
    if ($missing) {
        Write-Host "SKIP  $($t.Name) (falta $missing)" -ForegroundColor Yellow
        $script:Skipped++
        return
    }

    $vvpFile = "$Build/sim_$($t.Name).vvp"
    $logFile = "$Build/$($t.Name).log"

    Write-Host "=== $($t.Name) ===" -ForegroundColor Cyan

    $compileOut = & iverilog -g2005 -o $vvpFile @($t.Src) $t.Tb 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR DE COMPILACIÓN" -ForegroundColor Red
        $compileOut | ForEach-Object { Write-Host $_ }
        $script:Failed++
        return
    }
    if ($compileOut) { $compileOut | ForEach-Object { Write-Host $_ } }

    $simOut = & vvp $vvpFile 2>&1 | ForEach-Object { "$_" }
    $simOut | Set-Content -Path $logFile -Encoding UTF8
    $simOut | ForEach-Object { Write-Host $_ }

    # Los .vcd se generan en la raíz (rutas relativas de los testbenches): se mueven a build/
    Get-ChildItem -Path . -Filter "*.vcd" -File -ErrorAction SilentlyContinue |
        Move-Item -Destination $Build -Force

    $text = $simOut -join "`n"
    if (($text -match "TODAS LAS PRUEBAS PASARON") -and ($text -notmatch "(?m)^FAIL|TIMEOUT")) {
        Write-Host ">>> $($t.Name): OK`n" -ForegroundColor Green
        $script:Passed++
    }
    else {
        Write-Host ">>> $($t.Name): FALLÓ`n" -ForegroundColor Red
        $script:Failed++
    }
}

# ------------------------------------------------------------------
# Selección y ejecución
# ------------------------------------------------------------------
$selected = @($Tests | Where-Object { $Test -eq "all" -or $_.Name -eq $Test })
if ($selected.Count -eq 0) {
    Write-Host "No existe el testbench '$Test'." -ForegroundColor Red
    Show-Tests
    exit 1
}

foreach ($t in $selected) { Invoke-Test $t }

Write-Host "Resumen: $($script:Passed) OK, $($script:Failed) con fallos, $($script:Skipped) omitidos"

# ------------------------------------------------------------------
# GTKWave (opcional)
# ------------------------------------------------------------------
if ($Wave) {
    $vcd = "$Build/" + [System.IO.Path]::GetFileNameWithoutExtension($selected[0].Tb) + ".vcd"
    if (-not (Test-Path $vcd)) {
        Write-Host "No se encontró $vcd (¿el testbench definió `$dumpfile?)." -ForegroundColor Yellow
    }
    elseif (-not (Get-Command gtkwave -ErrorAction SilentlyContinue)) {
        Write-Host "GTKWave no está instalado o no está en el PATH." -ForegroundColor Yellow
    }
    else {
        Write-Host "Abriendo $vcd en GTKWave..."
        # Si existe waves/<nombre>.gtkw, se abre con las señales ya acomodadas
        $save = "waves/$($selected[0].Name).gtkw"
        if (Test-Path $save) { Start-Process gtkwave -ArgumentList $vcd, $save }
        else { Start-Process gtkwave -ArgumentList $vcd }
    }
}

if ($script:Failed -eq 0) { exit 0 } else { exit 1 }
