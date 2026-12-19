#Requires -Version 5.1
<#
.SYNOPSIS
    Своя музыка, VK Музыка и Яндекс Музыка в консоли PowerShell (Windows) с обложками, текстом песни и волной.

.DESCRIPTION
    Консольный плеер с тремя вкладками (клавиша Tab переключает по кругу:
    Плейлист -> VK Музыка -> Яндекс Музыка):
      * Плейлист  - ваша музыка из папки Music рядом со скриптом (создаётся автоматически;
                    можно указать другую папку в -MusicFolder). Поддерживаются .mp3, .wav, .wma, .m4a, .aac, .flac;
                    подпапки тоже просматриваются. Новые файлы подхватываются автоматически
                    (или по F5), клавиша O открывает папку в Проводнике;
      * VK Музыка - ваш список аудио из ВКонтакте. Нужен токен VK (access token с правом audio):
                    введите его клавишей K на вкладке или параметром -VkToken. Токен хранится
                    в файле vk-token.txt рядом со скриптом. Как получить токен - написано в файле
                    VK-README.txt (создаётся рядом со скриптом) и на самой вкладке VK Музыка.
                    Клавиша W запускает "Мою волну": рекомендации VK (audio.getRecommendations),
                    а если метод недоступен или рекомендации закончились - ваши треки VK вперемешку.
                    Клавиша F (или /) ищет по вашему списку VK (фильтр по исполнителю/названию; пустой
                    ввод сбрасывает фильтр). Клавиша B открывает отдельное окно ваших плейлистов VK:
                    стрелки - выбор, Enter - загрузить плейлист в список, F5 - обновить, Esc - закрыть;
                    первый пункт окна возвращает ваш полный список.
      * Яндекс Музыка - поиск треков и "Моя волна": клавиша F (или /) на вкладке открывает строку
                    поиска (до 20 треков с длительностью), W запускает персональную "Мою волну"
                    (бесконечная очередь: следующие треки подгружаются автоматически). Enter - играть
                    выбранный трек, номер + Enter - по номеру, F5 - повторить поиск, R - перезапустить
                    трек/обновить волну, стрелки <-/-> - переключение треков. Нужен токен Яндекс Музыки
                    (клавиша K на вкладке; хранится в yandex-token.txt; как получить - YANDEX-README.txt).
                    Вход по коду (K -> ввести "код") даёт токен с автоматическим продлением, поэтому
                    токен не заканчивается и "Моя волна" может работать постоянно; при сбое связи
                    волна не выключается, а повторяет попытку и продолжает играть.
                    Клавиша B открывает отдельное окно ваших плейлистов Яндекс Музыки: стрелки - выбор,
                    Enter - загрузить выбранный плейлист в список вкладки, F5 - обновить, Esc - закрыть;
                    первый пункт окна возвращает результаты поиска. Для плейлистов нужен токен.
                    Поиск работает и без токена, но тогда Яндекс отдаёт только 30-секундные превью;
                    с токеном играют полные треки. Треки сохраняются в кэш (%TEMP%\PsRadioYandexCache)
                    и играют через проигрыватель Windows; обложка - из альбома Яндекс Музыки, текст песни
                    ищется как обычно. «Моя волна» каждый раз разная на одном и том же токене: плеер
                    продолжает цепочку (queue + фидбек trackStarted/trackFinished/skip), меняет настройки
                    станции (настроение и разнообразие) и не повторяет недавно игравшие треки (до 100 на токен).

    Звук воспроизводит Windows Media Player (WMPlayer.OCX), панель управления и списки
    рисуются прямо в консоли. В широком окне (от 84 колонок и 20 строк) слева выводится
    обложка трека (для файлов - встроенная из тегов, а если её нет - поиск в интернете
    по исполнителю и названию через iTunes Search API / Deezer API с кэшем на диске;
    для VK - из альбома, для Яндекс Музыки - из альбома; если обложки нет нигде - одна из обложек по
    умолчанию из папки Covers рядом со скриптом, стабильно выбранная по треку) и полоса
    времени с названием (заполненная часть полосы - случайного яркого цвета).
    Обложка рисуется крупно, больше половины ширины окна; клавиша C переключает три стиля:
    "3D-обложка" (вращающаяся на полные 360° портретная карточка на прозрачном фоне -
    чуть уже квадрата, 0.88 ширины от высоты, обложка вписана по высоте с центральным
    кадрированием; без звёзд, кольца и диска; спереди - обложка, сзади - та же обложка
    в тёмном холодном тоне с рамкой, поэтому полный оборот 360° хорошо заметен; видна
    толщина), "арт" (квадратная обложка крупно, как настоящая картинка) и "ASCII"
    (обложка из цветных символов, текстура 160x160, расширенная шкала из 28 символов).
    В Windows Terminal 1.22+ стили "3D-обложка" и "арт" рисуются как настоящие
    пиксельные картинки через Sixel: полноцветная текстура 1024x1024 (24 бита на пиксель,
    без палитры и дизеринга, высококачественное уменьшение/бикубика и повышение резкости),
    адаптивная палитра до 255 цветов, HD-качество без символьной сетки; размер картинки
    подстраивается под знакоместа терминала (RADIO_HD_ART=0 отключает HD-арт). Кадры HD-арта
    непрозрачные (фон = цвет терминала), поэтому при вращении и анимации новый кадр заменяет
    старый без очистки и мерцания. Radio.cmd сам открывает Windows Terminal, если он
    установлен (RADIO_NO_WT=1 - запуск в текущей консоли). Кнопка Radio (Radio-Setup.exe или
    Radio.vbs рядом со скриптом, либо ярлык Radio.lnk) запускает Radio.ps1 -Launch: скрытый
    PowerShell сам находит Windows Terminal (wt.exe в PATH или в %LOCALAPPDATA%\Microsoft\WindowsApps)
    и открывает плеер в нём, а если wt.exe недоступен - открывает обычное окно PowerShell
    с плеером (без cmd и без ошибок с путём wt.exe). Radio-Setup.exe при отсутствии Windows
    Terminal предлагает автоматически скачать и установить официальный пакет Microsoft
    (Windows 10 сборки 19041+ / Windows 11), чтобы HD-обложки работали у всех.
    Если Sixel недоступен (классическая консоль, старый терминал), включается запасной
    символьный режим: в Windows Terminal (Cascadia Mono) и в классической консоли с
    установленным Cascadia Mono (шрифт переключается на время работы плеера и возвращается
    при выходе) - точки Брайля 2x4 на знакоместо (до 128x128+ пикселей на обложку; вывод
    на время работы переключается на UTF-8); с RADIO_COVER_MODE=quad / RADIO_QUAD_BLOCKS=1 -
    квадранты 2x2; с RADIO_COVER_MODE=half или на шрифтах без Брайля - безопасные полублоки
    ▀▄█. "ASCII" остаётся символьным стилем в любом терминале.
    В узком окне - обычный текстовый вид. Активная вкладка выделяется белым текстом.

    Клавиша L (или Д) включает режим текста песни: по центру сверху - большая чёткая
    3D-обложка без фона, под ней - текст песни (текущая строка яркая, соседние
    приглушены; при обновлении времени текст не перерисовывается и не моргает), внизу -
    волна-эквалайзер (из полублоков ▄ █ - без символов, которых нет в шрифте), показывающая ритм музыки. Текст берётся из тегов файла (ID3v2 USLT /
    TXXX Lyrics, FLAC LYRICS) или из файла с тем же именем .lrc (синхронизация по времени) /
    .txt рядом с песней; если вложенного текста нет - плеер ищет его в интернете (LRCLIB
    API: синхронизированный или обычный текст, кэш в %TEMP%\PsRadioLyricsCache). Если
    обложки нет - показывается обложка по умолчанию из Covers. L или Esc возвращают в
    обычный экран; управление (пробел, стрелки, громкость, T - трей, Q - выход) работает
    и в этом режиме.

    Клавиша T (или кнопка "свернуть" у окна консоли) убирает окно в трей - в скрытые
    значки области уведомлений; музыка продолжает играть. Команды для свёрнутого режима
    находятся в меню значка (правый клик): пауза/продолжить, следующий и предыдущий трек,
    стоп, громче/тише, без звука, смена стиля обложки, показать окно, выход. Двойной или
    одиночный левый щелчок по значку возвращает окно.
    Пока плеер запущен, работают глобальные горячие клавиши (даже когда окно свёрнуто в трей
    или не в фокусе): Alt+Space - пауза/продолжить, Alt+L - следующий трек, Alt+J - предыдущий,
    Alt+Up / Alt+Down - громкость +/-1%, Alt+M - без звука, Alt+S - стоп, Alt+G - заново,
    Alt+T - показать окно, Alt+C - стиль обложки, Alt+W - волна.
    Колесо мыши прокручивает список текущей вкладки (и окно плейлистов) ровно на один трек за
    щелчок; с зажатым Alt колесо меняет громкость (+/-5% за щелчок). Стрелки вверх/вниз, +/-
    и Alt+Up/Alt+Down меняют громкость по 1%; стрелки влево/вправо - переключение треков.
    Полная справка по всем клавишам, сочетаниям и действиям - клавиша F1 или ? (в трее - меню
    значка с подсказками горячих клавиш, включая "Заново" (Alt+G) и "Моя волна" (Alt+W)).
    Клавиша K открывает окно входа в аккаунт: Enter открывает браузер (Яндекс - OAuth-ссылка
    способа 2 для получения токена, VK - страницу авторизации), Tab позволяет вставить токен
    вручную, Esc - отмена. На вкладке Яндекс Музыка при входе с токеном автоматически
    показываются лайкнутые треки ("Мне нравится").

    Клавиша E переключает режим повтора: весь список -> один текущий трек -> повтор выключен.
    Клавиша Z включает/выключает перемешивание: следующие треки выбираются случайно, без
    повторов, пока не прозвучат все; при выключенном повторе после прохода всех треков
    воспроизведение останавливается. Текущий режим показан в правом верхнем углу.

.PARAMETER Track
    Номер или часть имени файла из плейлиста: -Track 3 или -Track "Moonlight".

.PARAMETER Tab
    С какой вкладки начать: Music (по умолчанию), VK или Yandex.

.PARAMETER MusicFolder
    Папка с вашей музыкой (по умолчанию - подпапка Music рядом со скриптом).

.PARAMETER VkToken
    Токен VK (access token с правом audio) для вкладки VK Музыка. Можно передать сам токен
    или ссылку, в которой есть access_token=...; токен сохраняется в vk-token.txt рядом со скриптом.

.PARAMETER Volume
    Начальная громкость 0..100 (по умолчанию 30).

.PARAMETER Seconds
    Автоматически завершить работу через N секунд (0 - без ограничения).

.PARAMETER List
    Показать содержимое плейлиста, статус VK и Яндекс Музыки, затем выйти.

.PARAMETER NoUi
    Простой текстовый режим (без панели); управление клавишами сохраняется.

.NOTES
    Если PowerShell запрещает запуск .ps1 (политика ExecutionPolicy), запустите Radio.cmd
    или выполните: powershell.exe -ExecutionPolicy Bypass -File .\Radio.ps1

.EXAMPLE
    .\Radio.ps1
.EXAMPLE
    .\Radio.ps1 -Tab Music
.EXAMPLE
    .\Radio.ps1 -Track "Moonlight"
.EXAMPLE
    .\Radio.ps1 -Tab VK
.EXAMPLE
    .\Radio.ps1 -Tab Yandex
.EXAMPLE
    .\Radio.ps1 -VkToken "ваш_токен"
.EXAMPLE
    .\Radio.ps1 -List
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Track,

    [ValidateSet('Music', 'VK', 'Yandex')]
    [string]$Tab = 'Music',

    [string]$MusicFolder,

    [string]$VkToken,

    [ValidateRange(0, 100)]
    [int]$Volume = 30,

    [ValidateRange(0, 86400)]
    [int]$Seconds = 0,

    [switch]$List,

    [switch]$NoUi,

    [switch]$NoReconnect,

    [switch]$Launch
)

# -Launch: режим кнопки запуска (Radio.vbs / ярлык Radio.lnk). Скрытый процесс PowerShell сам находит Windows Terminal
# (wt.exe в PATH или в %LOCALAPPDATA%\Microsoft\WindowsApps) и открывает плеер в нём (PowerShell напрямую, без cmd);
# если Windows Terminal не найден или не запустился - открывает обычное окно PowerShell с плеером. Ошибок с путём wt.exe нет.
if ($Launch) {
    $scriptPath = $PSCommandPath
    $scriptDir = Split-Path -Parent $scriptPath
    $fwd = ''
    foreach ($name in $PSBoundParameters.Keys) {
        if ($name -eq 'Launch') { continue }
        $val = $PSBoundParameters[$name]
        if ($val -is [switch]) { if ($val.IsPresent) { $fwd += ' -' + $name } }
        else { $fwd += ' -' + $name + ' "' + ([string]$val -replace '"', '\"') + '"' }
    }
    $psExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    if (-not (Test-Path -LiteralPath $psExe)) { $psExe = 'powershell.exe' }
    $noWt = $false
    try { if ([string]$env:RADIO_NO_WT -eq '1') { $noWt = $true } } catch { }
    $wtExe = $null
    if (-not $noWt) {
        $cands = New-Object System.Collections.Generic.List[string]
        try {
            $cmd = Get-Command wt.exe -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($cmd -and $cmd.Source) { $cands.Add([string]$cmd.Source) }
        } catch { }
        try { if ($env:LOCALAPPDATA) { $cands.Add((Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\wt.exe')) } } catch { }
        foreach ($c in $cands) {
            try { if ($c -and (Test-Path -LiteralPath $c -PathType Leaf)) { $wtExe = $c; break } } catch { }
        }
    }
    $started = $false
    if ($wtExe) {
        $wtArgs = '-w -1 new-tab -d "' + $scriptDir + '" powershell.exe -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "' + $scriptPath + '"' + $fwd
        try {
            Start-Process -FilePath $wtExe -ArgumentList $wtArgs -WorkingDirectory $scriptDir -WindowStyle Normal -ErrorAction Stop
            $started = $true
        } catch { $started = $false }
    }
    if (-not $started) {
        $psArgs = '-NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "' + $scriptPath + '"' + $fwd
        try { Start-Process -FilePath $psExe -ArgumentList $psArgs -WorkingDirectory $scriptDir -WindowStyle Normal -ErrorAction Stop } catch { }
    }
    exit 0
}

# PowerShell 7 по умолчанию работает в MTA, а COM-объекту Windows Media Player нужен STA.
if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne [System.Threading.ApartmentState]::STA) {
    $hostExe = (Get-Process -Id $PID).Path
    if ($hostExe -match 'powershell_ise') { $hostExe = Join-Path $PSHOME 'powershell.exe' }
    $argList = @('-NoLogo', '-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', $PSCommandPath)
    foreach ($name in $PSBoundParameters.Keys) {
        $val = $PSBoundParameters[$name]
        if ($val -is [switch]) { if ($val.IsPresent) { $argList += "-$name" } }
        else { $argList += "-$name"; $argList += [string]$val }
    }
    & $hostExe @argList
    exit $LASTEXITCODE
}

# Станции с рекламными блоками в эфире (Record main, Европа Плюс, DFM, Maximum, Хит FM,
# Русское Радио) заменены на музыкальные потоки без рекламы.
$script:BuiltinStations = @()

$script:KeyActions = @{
    'n' = 'next'; 'т' = 'next'
    'p' = 'prev'; 'з' = 'prev'
    's' = 'stop'; 'ы' = 'stop'
    'm' = 'mute'; 'ь' = 'mute'
    'r' = 'reconnect'; 'к' = 'reconnect'
    'o' = 'openfolder'; 'щ' = 'openfolder'
    'k' = 'vktoken'; 'л' = 'vktoken'
    'f' = 'ysearch'; 'а' = 'ysearch'
    'w' = 'wave'; 'ц' = 'wave'
    'c' = 'coverstyle'; 'с' = 'coverstyle'
    't' = 'traytoggle'; 'е' = 'traytoggle'
    'l' = 'lyrics'; 'д' = 'lyrics'
    'b' = 'playlists'; 'и' = 'playlists'
    'e' = 'repeat'; 'у' = 'repeat'
    'z' = 'shuffle'; 'я' = 'shuffle'
    'q' = 'quit'; 'й' = 'quit'
}

$script:AudioExtensions = @('.mp3', '.wav', '.wma', '.m4a', '.aac', '.flac')

function Get-AllStations {
    # Радио удалено из плеера; функция оставлена для совместимости и возвращает пустой список.
    $list = [System.Collections.Generic.List[object]]::new()
    return ,$list
}
function Show-Playlist {
    $count = $script:Music.Count
    Write-Output "Плейлист ($count) - папка: $($script:MusicFolder)"
    if ($count -eq 0) {
        Write-Output '  Плейлист пуст. Положите аудиофайлы (.mp3, .wav, .wma, .m4a, .aac, .flac) в эту папку.'
        return
    }
    for ($i = 0; $i -lt $count; $i++) {
        Write-Output ("{0,2}. {1}" -f ($i + 1), $script:Music[$i].Name)
    }
}

function Resolve-MusicIndex {
    param([string]$Spec)
    $s = $Spec.Trim()
    if (-not $s) { throw 'Не указан трек.' }
    if ($script:Music.Count -eq 0) { throw "Плейлист пуст. Положите аудиофайлы в папку: $($script:MusicFolder)" }
    $n = 0
    if ([int]::TryParse($s, [ref]$n)) {
        if ($n -ge 1 -and $n -le $script:Music.Count) { return ($n - 1) }
        throw "Нет трека с номером $n (всего треков: $($script:Music.Count)). Список: .\Radio.ps1 -List"
    }
    $hits = [System.Collections.Generic.List[int]]::new()
    for ($i = 0; $i -lt $script:Music.Count; $i++) {
        $t = $script:Music[$i]
        if ($t.Name -ieq $s -or $t.FileName -ieq $s) { return $i }
        if ($t.Name -ilike "*$s*") { $hits.Add($i) }
    }
    if ($hits.Count -eq 1) { return $hits[0] }
    if ($hits.Count -gt 1) {
        $variants = ($hits | ForEach-Object { "$($_ + 1). $($script:Music[$_].Name)" }) -join '; '
        throw "Названию '$Spec' подходит несколько треков: $variants. Уточните название или укажите номер."
    }
    throw "Трек '$Spec' не найден в плейлисте. Список: .\Radio.ps1 -List"
}

function Get-MusicFiles {
    $result = [System.Collections.Generic.List[object]]::new()
    if (-not $script:MusicFolder -or -not (Test-Path -LiteralPath $script:MusicFolder)) { return ,$result }
    try {
        $files = Get-ChildItem -LiteralPath $script:MusicFolder -File -Recurse -Force -ErrorAction SilentlyContinue |
            Where-Object { $script:AudioExtensions -contains $_.Extension.ToLowerInvariant() } |
            Sort-Object FullName
        $root = [IO.Path]::GetFullPath($script:MusicFolder).TrimEnd('\') + '\'
        foreach ($f in $files) {
            $name = [IO.Path]::GetFileNameWithoutExtension($f.Name)
            $rel = $f.FullName
            if ($rel.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
                $relDir = [IO.Path]::GetDirectoryName($rel.Substring($root.Length))
                if ($relDir) { $name = $relDir + '\' + $name }
            }
            $result.Add([pscustomobject]@{
                Name     = $name
                FileName = $f.Name
                Path     = $f.FullName
                Ext      = $f.Extension.ToLowerInvariant()
            })
        }
    } catch { }
    return ,$result
}

function Get-MusicFingerprint {
    $sb = [System.Text.StringBuilder]::new()
    if ($script:MusicFolder -and (Test-Path -LiteralPath $script:MusicFolder)) {
        try {
            $files = Get-ChildItem -LiteralPath $script:MusicFolder -File -Recurse -Force -ErrorAction SilentlyContinue |
                Where-Object { $script:AudioExtensions -contains $_.Extension.ToLowerInvariant() } |
                Sort-Object FullName
            foreach ($f in $files) {
                [void]$sb.Append($f.FullName).Append('|').Append($f.Length).Append('|').Append($f.LastWriteTimeUtc.Ticks).Append("`n")
            }
        } catch { }
    }
    return $sb.ToString()
}

function Set-Cursor {
    param([int]$Index)
    $script:CursorIndex = $Index
    if ($script:Tab -eq 'music') { $script:MusicCursor = $Index }
    elseif ($script:Tab -eq 'vk') { $script:VkCursor = $Index }
    elseif ($script:Tab -eq 'yandex') { $script:YandexCursor = $Index }
    else { $script:MusicCursor = $Index }
}

function Set-ListTop {
    param([int]$Top)
    $script:ListTop = $Top
    if ($script:Tab -eq 'music') { $script:MusicListTop = $Top }
    elseif ($script:Tab -eq 'vk') { $script:VkListTop = $Top }
    elseif ($script:Tab -eq 'yandex') { $script:YandexListTop = $Top }
    else { $script:MusicListTop = $Top }
}

function Switch-Tab {
    param([string]$Name)
    if ($Name -ne 'music' -and $Name -ne 'vk' -and $Name -ne 'yandex') { return }
    $script:Tab = $Name
    if ($Name -eq 'music') {
        Set-Cursor $script:MusicCursor
        Set-ListTop $script:MusicListTop
    } elseif ($Name -eq 'vk') {
        Set-Cursor $script:VkCursor
        Set-ListTop $script:VkListTop
    } else {
        Set-Cursor $script:YandexCursor
        Set-ListTop $script:YandexListTop
    }
    $script:InputBuffer = ''
    if (-not $script:UseUi) {
        if ($Name -eq 'music') { Set-Message "Вкладка: Плейлист (треков - $($script:Music.Count))." -DurationSeconds 3 }
        elseif ($Name -eq 'vk') { Set-Message "Вкладка: VK Музыка (треков - $($script:Vk.Count))." -DurationSeconds 3 }
        else { Set-Message "Вкладка: Яндекс Музыка (треков - $($script:Yandex.Count))." -DurationSeconds 3 }
    }
    $script:RedrawRequested = $true
    if ($Name -eq 'vk') { Enter-VkTab }
    elseif ($Name -eq 'yandex') { Enter-YandexTab }
}

function Get-ActiveCount {
    if ($script:Tab -eq 'vk') { return $script:Vk.Count }
    if ($script:Tab -eq 'yandex') { if ($null -ne $script:Yandex) { return $script:Yandex.Count } else { return 0 } }
    return $script:Music.Count
}

function Test-PlaybackActive {
    return ($script:State -eq 'playing' -or $script:State -eq 'starting' -or $script:State -eq 'buffering' -or $script:State -eq 'paused' -or $script:State -eq 'reconnecting')
}

function Update-MusicLibrary {
    param([switch]$Force)
    $fp = Get-MusicFingerprint
    if (-not $Force -and $script:LibraryScanned -and $fp -eq $script:MusicFingerprint) { return $false }
    $wasScanned = $script:LibraryScanned
    $oldCount = $script:Music.Count
    $oldPath = ''
    if ($script:CurrentSource -eq 'music' -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Music.Count) {
        $oldPath = $script:Music[$script:CurrentIndex].Path
    }
    $new = Get-MusicFiles
    $script:Music = $new
    $script:MusicFingerprint = $fp
    $script:LibraryScanned = $true
    $count = $new.Count
    if ($script:CurrentSource -eq 'music') {
        $found = -1
        if ($oldPath) {
            for ($i = 0; $i -lt $count; $i++) { if ($new[$i].Path -eq $oldPath) { $found = $i; break } }
        }
        if ($found -ge 0) {
            $script:CurrentIndex = $found
            if ($script:Tab -eq 'music') { Set-Cursor $found } else { $script:MusicCursor = $found }
        } elseif ($count -eq 0) {
            $script:CurrentIndex = -1
            if ($script:State -ne 'stopped' -and $script:State -ne 'idle' -and $script:State -ne 'failed') {
                try { $script:Wmp.controls.stop() } catch { }
                try { $script:Wmp.close() } catch { }
                $script:State = 'stopped'
                $script:StateSince = Get-Date
                $script:ReconnectAt = $null
                $script:MusicTagLabel = ''
                $script:TrackDuration = 0.0
                Set-Message 'Плейлист опустел - воспроизведение остановлено.' -DurationSeconds 4
            }
        } else {
            if ($script:CurrentIndex -ge $count) { $script:CurrentIndex = $count - 1 }
            if ($script:CurrentIndex -lt 0) { $script:CurrentIndex = 0 }
        }
    }
    if ($script:Tab -eq 'music') {
        if ($script:CursorIndex -ge $count) { Set-Cursor ([Math]::Max(0, $count - 1)) }
        if ($script:CursorIndex -lt 0) { Set-Cursor 0 }
    }
    if ($script:MusicCursor -ge $count) { $script:MusicCursor = [Math]::Max(0, $count - 1) }
    if ($script:MusicCursor -lt 0) { $script:MusicCursor = 0 }
    if ($wasScanned -and ($Force -or $oldCount -ne $count)) {
        if ($count -eq 0) { Set-Message 'Плейлист пуст. Положите музыку в папку Music (O - открыть) и нажмите F5.' -DurationSeconds 4 }
        else { Set-Message "Плейлист обновлён: треков - $count." -DurationSeconds 3 }
    }
    $script:RedrawRequested = $true
    return $true
}

function Open-MusicFolder {
    try {
        if (-not (Test-Path -LiteralPath $script:MusicFolder)) { [void](New-Item -ItemType Directory -Path $script:MusicFolder -Force) }
        Start-Process -FilePath 'explorer.exe' -ArgumentList ('"' + $script:MusicFolder + '"')
        Set-Message "Открыта папка: $($script:MusicFolder)" -DurationSeconds 3
    } catch {
        Set-Message "Не удалось открыть папку: $($_.Exception.Message)" -IsError
    }
}

# ============================== VK Музыка ==============================

function ConvertTo-VkToken {
    param([string]$Raw)
    if (-not $Raw) { return '' }
    $t = $Raw.Trim()
    $t = $t.Trim('"', "'")
    if ($t -match 'access_token=([^&#\s]+)') { $t = $Matches[1] }
    try { $t = [Uri]::UnescapeDataString($t) } catch { }
    if ($t -notmatch '^[A-Za-z0-9._-]{8,}$') { return '' }
    return $t
}

function Get-SavedVkToken {
    try {
        if (-not (Test-Path -LiteralPath $script:VkTokenFile)) { return '' }
        $raw = [IO.File]::ReadAllText($script:VkTokenFile, [Text.Encoding]::UTF8)
        return (ConvertTo-VkToken $raw)
    } catch { return '' }
}

function Set-VkToken {
    param([string]$Raw)
    $t = ConvertTo-VkToken $Raw
    if (-not $t) { return '' }
    if ($script:CurrentSource -eq 'vk') {
        try { if ($script:Wmp) { $script:Wmp.controls.stop(); $script:Wmp.close() } } catch { }
        $script:CurrentSource = ''
        $script:CurrentIndex = -1
        $script:State = 'stopped'
        $script:StateSince = Get-Date
        $script:FailedReason = ''
        $script:ReconnectAt = $null
        $script:TrackDuration = 0.0
        $script:MusicTagLabel = ''
    }
    $script:VkToken = $t
    $script:Vk = [System.Collections.Generic.List[object]]::new()
    $script:VkLoaded = $false
    $script:VkError = ''
    $script:VkLoadedAt = $null
    $script:VkCursor = 0
    $script:VkListTop = 0
    $script:VkOwnList = [System.Collections.Generic.List[object]]::new()
    $script:VkBaseList = [System.Collections.Generic.List[object]]::new()
    $script:VkFilter = ''
    $script:VkPlaylistActive = $null
    $script:VkPlaylistTracks = $null
    $script:VkPlaylists = [System.Collections.Generic.List[object]]::new()
    $script:VkPlaylistsLoaded = $false
    $script:VkPlaylistsError = ''
    $script:VkPlayingKey = ''
    $script:VkUserId = 0
    Stop-VkWaveState
    if ($script:Tab -eq 'vk') { Set-Cursor 0; Set-ListTop 0 }
    $script:VkSaveError = ''
    try {
        [IO.File]::WriteAllText($script:VkTokenFile, $t + "`r`n", [System.Text.Encoding]::ASCII)
    } catch {
        $script:VkSaveError = $_.Exception.Message
    }
    $script:RedrawRequested = $true
    return $t
}

function Initialize-VkReadme {
    try {
        $lines = @(
            'VK Музыка в Radio.ps1 - как получить токен (API key)'
            ''
            'Токен нужен для доступа к вашему списку аудио VK (метод audio.get).'
            ''
            'ВАЖНО: VK отключил доступ к аудио для приложения Kate Mobile, поэтому токены,'
            'полученные по старой инструкции (client_id=2685278), теперь дают ошибку'
            '"Unknown method passed" (код 3). Используйте ссылки ниже.'
            ''
            '1. Откройте в браузере, где вы вошли в VK, ссылку N1 (клиент VK Музыка):'
            ''
            "   $($script:VkAuthUrl)"
            ''
            '2. Разрешите доступ приложению (в правах должно быть "Аудио" / audio, offline).'
            '   Вас перебросит на пустую страницу oauth.vk.com/blank.html.'
            '3. Скопируйте из адресной строки значение параметра access_token=...'
            '   (всё, что идёт после access_token= и до знака &).'
            '4. Запустите Radio.ps1, перейдите на вкладку "VK Музыка" (клавиша Tab)'
            '   и нажмите K - откроется окно входа: Enter откроет браузер, Tab позволит вставить токен.'
            '   Либо запустите: .\Radio.ps1 -VkToken "ВАШ_ТОКЕН"'
            ''
            'Если ссылка N1 не подошла (ошибка "токен не подходит для аудио" или'
            '"Access denied"), попробуйте ссылку N2 (клиент Маруся):'
            ''
            "   $($script:VkAuthUrlAlt)"
            ''
            'Токен сохраняется в файле vk-token.txt рядом со скриптом в открытом виде.'
            'Никому его не передавайте: он даёт доступ к вашему аккаунту VK.'
            'Чтобы сменить токен - нажмите K на вкладке VK Музыка.'
            ''
            'Что умеет вкладка VK Музыка:'
            '- W - "Моя волна" (рекомендации VK, а если недоступны - ваши треки вперемешку).'
            '- F (или /) - поиск по своему списку VK (фильтр по исполнителю/названию; пустой ввод - сброс).'
            '- B - отдельное окно ваших плейлистов VK: стрелки/PgUp/PgDn/колесо - выбор, Enter - загрузить, F5 - обновить, Esc или B - закрыть.'
            ''
            'Клавиши и действия (буквы работают и в русской раскладке):'
            '- Tab - сменить вкладку (Плейлист / VK Музыка / Яндекс Музыка).'
            '- Enter или цифры + Enter - играть выбранный трек или трек по номеру (Backspace - стереть номер).'
            '- <- / -> (или N / P) - предыдущий / следующий трек; Пробел - пауза/продолжить; S - стоп; R - заново.'
            '- M - без звука; E - повтор (весь список -> один текущий трек -> выкл); Z - перемешивание.'
            '- Громкость: Вверх/Вниз, +/-, Alt+Up/Alt+Down - по 1%; Alt+колесо мыши - по 5%.'
            '- Колесо мыши - прокрутка списка текущей вкладки и окна плейлистов по одному пункту за щелчок.'
            '- C - стиль обложки (3D-обложка -> арт -> ASCII); L - текст песни (L или Esc - выход).'
            '- F5 - обновить список/плейлист; T - свернуть в трей/показать окно; Q или Ctrl+C - выход;'
            '  Esc - стоп (если играет) или выход (если остановлено); F1 или ? - полная справка.'
            '- Окно входа K: Enter - открыть браузер, Tab - вставить токен, Esc - отмена.'
            ''
            'Меню значка в трее (правый клик; левый или двойной клик - показать окно):'
            'Показать окно (Alt+T), Пауза/Продолжить (Alt+Space), Следующий трек (Alt+L),'
            'Предыдущий трек (Alt+J), Стоп (Alt+S), Заново (Alt+G), Громче (+1%) (Alt+Up),'
            'Тише (-1%) (Alt+Down), Без звука (Alt+M), Моя волна (Alt+W),'
            'Сменить стиль обложки (Alt+C), Выход. Сочетания Alt+... работают всегда, даже из трея.'
            ''
            'Треки, которые VK отдаёт в формате HLS (ссылка ...m3u8), плеер сам скачивает,'
            'расшифровывает и кэширует во временной папке PsRadioVkCache (кэш живёт 2 часа),'
            'после чего играет их через Windows Media Player как обычный файл.'
            ''
            'Если VK отвечает ошибкой "токен недействителен или истёк" (код 5) - получите'
            'новый токен по ссылке (например, в другом браузере или выйдя из VK перед'
            'открытием ссылки).'
        )
        [IO.File]::WriteAllLines($script:VkReadmeFile, $lines, (New-Object System.Text.UTF8Encoding($true)))
    } catch { }
}

function Get-VkErrorText {
    param($Err)
    $code = 0
    $msg = ''
    try { $code = [int]$Err.error_code } catch { }
    try { $msg = [string]$Err.error_msg } catch { }
    switch ($code) {
        3  { return 'токен не подходит для аудио - VK отключил аудио для этого приложения; получите новый токен (VK-README.txt)' }
        5  { return 'токен недействителен или истёк' }
        15 { return 'токену не разрешён доступ к аудио (нужно право audio)' }
        6  { return 'слишком много запросов к VK, повторите позже' }
        18 { return 'слишком много запросов к VK, повторите позже' }
        29 { return 'исчерпан лимит запросов VK на сегодня' }
    }
    if ($code -ne 0) { return "ошибка VK API (код ${code}): $msg" }
    if ($msg) { return $msg }
    return 'неизвестная ошибка VK API'
}

function Get-VkApiResponse {
    param([string]$Method, [hashtable]$Query = @{})
    if (-not $script:VkToken) { throw 'Токен VK не задан.' }
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    $base = [string]$script:VkApiBase
    if (-not $base) { $base = 'https://api.vk.com/method/' }
    if (-not $base.EndsWith('/')) { $base += '/' }
    $pairs = [ordered]@{ access_token = $script:VkToken; v = $script:VkApiVersion; https = 1; lang = 'ru' }
    foreach ($k in $Query.Keys) { $pairs[$k] = $Query[$k] }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append($base).Append($Method).Append('?')
    foreach ($k in $pairs.Keys) {
        [void]$sb.Append([Uri]::EscapeDataString([string]$k)).Append('=').Append([Uri]::EscapeDataString([string]$pairs[$k])).Append('&')
    }
    $url = $sb.ToString().TrimEnd('&')
    try {
        $req = [System.Net.HttpWebRequest]::Create($url)
        $req.Method = 'GET'
        $req.Timeout = 12000
        $req.ReadWriteTimeout = 12000
        $req.UserAgent = 'PsRadio/1.0'
        $req.Accept = 'application/json'
        $resp = $req.GetResponse()
        try {
            $sr = New-Object System.IO.StreamReader($resp.GetResponseStream(), [System.Text.Encoding]::UTF8)
            try { return $sr.ReadToEnd() } finally { $sr.Close() }
        } finally { $resp.Close() }
    } catch [System.Net.WebException] {
        $we = $_.Exception
        if ($we.Response) {
            try {
                $sr2 = New-Object System.IO.StreamReader($we.Response.GetResponseStream(), [System.Text.Encoding]::UTF8)
                try { $body = $sr2.ReadToEnd() } finally { $sr2.Close() }
                if ($body) { return $body }
            } catch { }
        }
        if ($we.Status -eq [System.Net.WebExceptionStatus]::Timeout) { throw 'VK не отвечает (превышено время ожидания).' }
        throw ('нет связи с VK: ' + $we.Message)
    }
}

function ConvertTo-VkAudioItems {
    param($Data)
    $result = [System.Collections.Generic.List[object]]::new()
    if ($null -eq $Data) { return ,$result }
    $resp = $Data.response
    if ($null -eq $resp) { return ,$result }
    $items = @()
    if ($resp -is [System.Array]) { $items = @($resp) }
    elseif ($null -ne $resp.PSObject.Properties['items'] -and $null -ne $resp.items) { $items = @($resp.items) }
    foreach ($it in $items) {
        if ($null -eq $it) { continue }
        $url = ''
        try { $url = [string]$it.url } catch { }
        if (-not $url) { continue }
        $artist = ''
        $title = ''
        try { $artist = (([string]$it.artist) -replace '[\x00-\x1F]', ' ' -replace '\s+', ' ').Trim() } catch { }
        try { $title = (([string]$it.title) -replace '[\x00-\x1F]', ' ' -replace '\s+', ' ').Trim() } catch { }
        $name = ''
        if ($artist -and $title) { $name = "$artist - $title" }
        elseif ($title) { $name = $title }
        elseif ($artist) { $name = $artist }
        else { $name = 'Без названия' }
        $dur = 0
        try { $dur = [int]$it.duration } catch { $dur = 0 }
        $oid = [long]0
        $aid = [long]0
        try { $oid = [long]$it.owner_id } catch { }
        try { $aid = [long]$it.id } catch { }
        $coverUrl = ''
        try {
            $th = $null
            if ($null -ne $it.PSObject.Properties['album'] -and $null -ne $it.album) {
                if ($null -ne $it.album.PSObject.Properties['thumb']) { $th = $it.album.thumb }
            }
            if ($null -eq $th -and $null -ne $it.PSObject.Properties['thumb']) { $th = $it.thumb }
            if ($null -ne $th) {
                foreach ($fn in @('photo_600', 'photo_1200', 'photo_270', 'photo_135', 'photo_68', 'photo_34')) {
                    if ($null -ne $th.PSObject.Properties[$fn]) {
                        $cand = [string]$th.$fn
                        if ($cand) { $coverUrl = $cand; break }
                    }
                }
            }
        } catch { }
        $result.Add([pscustomobject]@{ Name = $name; Artist = $artist; Title = $title; Duration = $dur; Url = $url; OwnerId = $oid; Id = $aid; CoverUrl = $coverUrl })
    }
    return ,$result
}

function Get-VkAudioList {
    # Список аудио VK: свой (без параметров) или треки плейлиста (PlaylistId/OwnerId/AccessKey).
    param([string]$PlaylistId = '', [string]$OwnerId = '', [string]$AccessKey = '')
    $result = [System.Collections.Generic.List[object]]::new()
    $offset = 0
    $pageSize = 100
    $total = -1
    $pages = 0
    $maxPages = 10
    while ($pages -lt $maxPages) {
        $query = @{ count = $pageSize; offset = $offset }
        if ($PlaylistId) {
            $query['playlist_id'] = $PlaylistId
            if ($OwnerId) { $query['owner_id'] = $OwnerId }
            if ($AccessKey) { $query['access_key'] = $AccessKey }
        }
        $raw = Get-VkApiResponse -Method 'audio.get' -Query $query
        $data = $null
        try { $data = $raw | ConvertFrom-Json } catch { throw 'VK вернул некорректный ответ.' }
        if ($null -ne $data -and $data.PSObject.Properties['error']) { throw (Get-VkErrorText $data.error) }
        if ($null -eq $data -or $null -eq $data.response) { throw 'VK вернул пустой ответ.' }
        $parsed = ConvertTo-VkAudioItems $data
        $cnt = $parsed.Count
        try { $cnt = [int]$data.response.count } catch { $cnt = $parsed.Count }
        if ($total -lt 0) { $total = $cnt }
        foreach ($t in $parsed) { $result.Add($t) }
        $pages++
        if ($parsed.Count -eq 0) { break }
        $offset += $parsed.Count
        if ($total -ge 0 -and $offset -ge $total) { break }
        if ($parsed.Count -lt $pageSize) { break }
    }
    return ,$result
}

function Get-VkRecommendations {
    param([int]$Count = 20, [int]$Offset = 0)
    $raw = Get-VkApiResponse -Method 'audio.getRecommendations' -Query @{ count = $Count; offset = $Offset }
    $data = $null
    try { $data = $raw | ConvertFrom-Json } catch { throw 'VK вернул некорректный ответ.' }
    if ($null -ne $data -and $data.PSObject.Properties['error']) { throw (Get-VkErrorText $data.error) }
    if ($null -eq $data -or $null -eq $data.response) { throw 'VK вернул пустой ответ.' }
    $list = ConvertTo-VkAudioItems $data
    $total = $list.Count
    try { if ($null -ne $data.response.PSObject.Properties['count']) { $total = [int]$data.response.count } } catch { }
    return @{ Items = $list; Total = $total }
}

# ============================== VK: плейлисты и поиск по своему списку ==============================

function Get-VkUserId {
    # ID текущего пользователя VK (users.get), кэшируется. 0 - если узнать не удалось.
    if ($script:VkUserId -and [long]$script:VkUserId -gt 0) { return [long]$script:VkUserId }
    if (-not $script:VkToken) { return [long]0 }
    try {
        $raw = Get-VkApiResponse -Method 'users.get' -Query @{}
        $data = $raw | ConvertFrom-Json
        if ($null -ne $data -and $null -ne $data.PSObject.Properties['error']) { return [long]0 }
        if ($null -ne $data -and $null -ne $data.response) {
            $arr = @($data.response)
            if ($arr.Count -gt 0 -and $null -ne $arr[0].id) {
                $script:VkUserId = [long]$arr[0].id
                return [long]$script:VkUserId
            }
        }
    } catch { }
    return [long]0
}

function ConvertTo-VkPlaylists {
    param($Data)
    $res = [System.Collections.Generic.List[object]]::new()
    if ($null -eq $Data) { return ,$res }
    $resp = $Data.response
    if ($null -eq $resp) { return ,$res }
    $items = @()
    if ($resp -is [System.Array]) { $items = @($resp) }
    elseif ($null -ne $resp.PSObject.Properties['items'] -and $null -ne $resp.items) { $items = @($resp.items) }
    foreach ($it in $items) {
        if ($null -eq $it) { continue }
        $id = ''
        try { if ($null -ne $it.PSObject.Properties['id'] -and $null -ne $it.id) { $id = [string]$it.id } } catch { }
        if (-not $id) { continue }
        $title = ''
        try { if ($null -ne $it.PSObject.Properties['title']) { $title = (([string]$it.title) -replace '[\x00-\x1F]', ' ' -replace '\s+', ' ').Trim() } } catch { }
        if (-not $title) { $title = 'Без названия' }
        $oid = [long]0
        try { if ($null -ne $it.PSObject.Properties['owner_id'] -and $null -ne $it.owner_id) { $oid = [long]$it.owner_id } } catch { }
        $cnt = 0
        foreach ($pf in @('count', 'size', 'tracks_count', 'audios_count')) {
            try { if ($null -ne $it.PSObject.Properties[$pf] -and $null -ne $it.$pf) { $cnt = [int]$it.$pf; break } } catch { }
        }
        $ak = ''
        try { if ($null -ne $it.PSObject.Properties['access_key'] -and $it.access_key) { $ak = [string]$it.access_key } } catch { }
        $descr = ''
        try { if ($null -ne $it.PSObject.Properties['description'] -and $it.description) { $descr = (([string]$it.description) -replace '\s+', ' ').Trim() } } catch { }
        $res.Add([pscustomobject]@{ Id = $id; OwnerId = $oid; Title = $title; Count = $cnt; AccessKey = $ak; Description = $descr })
    }
    return ,$res
}

function Get-VkPlaylists {
    # Список плейлистов пользователя VK (audio.getPlaylists).
    $result = [System.Collections.Generic.List[object]]::new()
    if (-not $script:VkToken) { throw 'Токен VK не задан.' }
    $uid = Get-VkUserId
    $offset = 0; $pageSize = 100; $pages = 0
    while ($pages -lt 3) {
        $query = @{ count = $pageSize; offset = $offset }
        if ($uid -gt 0) { $query['owner_id'] = $uid }
        $raw = Get-VkApiResponse -Method 'audio.getPlaylists' -Query $query
        $data = $null
        try { $data = $raw | ConvertFrom-Json } catch { throw 'VK вернул некорректный ответ.' }
        if ($null -ne $data -and $data.PSObject.Properties['error']) { throw (Get-VkErrorText $data.error) }
        if ($null -eq $data -or $null -eq $data.response) { throw 'VK вернул пустой ответ.' }
        $parsed = ConvertTo-VkPlaylists $data
        foreach ($p in $parsed) {
            if ($p.OwnerId -eq 0 -and $uid -gt 0) { $p.OwnerId = $uid }
            $result.Add($p)
        }
        $pages++
        if ($parsed.Count -eq 0 -or $parsed.Count -lt $pageSize) { break }
        $offset += $parsed.Count
    }
    return ,$result
}

function Get-VkTrackKey {
    param($Track)
    if ($null -eq $Track) { return '' }
    try { return ([string]$Track.OwnerId + '_' + [string]$Track.Id) } catch { return '' }
}

function Set-VkDisplayedList {
    # Заменяет отображаемый список VK (мой список / плейлист / результаты фильтра), сохраняя привязку к играющему треку.
    param($NewList)
    if ($null -eq $NewList) { $NewList = [System.Collections.Generic.List[object]]::new() }
    $key = ''
    if ($script:CurrentSource -eq 'vk') {
        try { $key = [string]$script:VkPlayingKey } catch { $key = '' }
        if (-not $key -and $null -ne $script:Vk -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Vk.Count) { $key = Get-VkTrackKey $script:Vk[$script:CurrentIndex] }
    }
    $script:Vk = $NewList
    $cnt = $NewList.Count
    if ($script:CurrentSource -eq 'vk') {
        $found = -1
        if ($key) {
            for ($i = 0; $i -lt $cnt; $i++) { if ((Get-VkTrackKey $NewList[$i]) -eq $key) { $found = $i; break } }
        } elseif ($script:CurrentIndex -lt $cnt) { $found = $script:CurrentIndex }
        $script:CurrentIndex = $found
    }
    if ($script:Tab -eq 'vk') {
        if ($cnt -le 0) { Set-Cursor 0 }
        elseif ($script:CursorIndex -lt 0 -or $script:CursorIndex -ge $cnt) { Set-Cursor ($cnt - 1) }
    }
    if ($script:VkCursor -lt 0) { $script:VkCursor = 0 }
    if ($script:VkCursor -ge $cnt) { $script:VkCursor = [Math]::Max(0, $cnt - 1) }
}

function Get-VkFilteredList {
    # Локальный поиск по списку VK: все слова запроса должны встречаться в «Исполнитель - Название» (без учёта регистра).
    param($List, [string]$Query)
    $out = [System.Collections.Generic.List[object]]::new()
    if ($null -eq $List) { return ,$out }
    $words = @(([string]$Query).ToLowerInvariant() -split '\s+' | Where-Object { $_ })
    if ($words.Count -eq 0) { foreach ($t in $List) { $out.Add($t) }; return ,$out }
    foreach ($t in $List) {
        if ($null -eq $t) { continue }
        $name = ([string]$t.Name).ToLowerInvariant()
        $ok = $true
        foreach ($w in $words) { if ($name.IndexOf($w) -lt 0) { $ok = $false; break } }
        if ($ok) { $out.Add($t) }
    }
    return ,$out
}

function Apply-VkFilter {
    # Применяет (или сбрасывает) фильтр к текущему базовому списку VK (мой список или выбранный плейлист).
    param([string]$Query, [switch]$Silent)
    $script:VkFilter = ([string]$Query).Trim()
    $base = $script:VkBaseList
    if ($null -eq $base) { $base = $script:Vk }
    if ($null -eq $base) { $base = $script:VkOwnList }
    if ($null -eq $base) { $base = [System.Collections.Generic.List[object]]::new() }
    $total = $base.Count
    $newList = $null
    if ($script:VkFilter) { $newList = Get-VkFilteredList -List $base -Query $script:VkFilter }
    else { $newList = $base }
    Set-VkDisplayedList $newList
    if ($script:Tab -eq 'vk') { Set-Cursor 0; Set-ListTop 0 }
    if ($script:VkCursor -lt 0) { $script:VkCursor = 0 }
    if ($script:VkCursor -ge $script:Vk.Count) { $script:VkCursor = [Math]::Max(0, $script:Vk.Count - 1) }
    if (-not $Silent) {
        if ($script:VkFilter) {
            if ($newList.Count -eq 0) { Set-Message ('VK: по запросу "' + $script:VkFilter + '" ничего не найдено (всего треков: ' + $total + ').') -DurationSeconds 4 -IsError }
            else { Set-Message ('VK: найдено треков - ' + $newList.Count + ' из ' + $total + ' (запрос: "' + $script:VkFilter + '").') -DurationSeconds 4 }
        } else {
            Set-Message ("VK: поиск сброшен, треков - " + $total + ".") -DurationSeconds 3
        }
    }
    $script:RedrawRequested = $true
}

function Invoke-VkFilterPrompt {
    # Поиск по своему списку VK (или по открытому плейлисту VK): F или / на вкладке VK Музыка.
    if (-not $script:Interactive) { return }
    if (-not $script:VkToken) { Set-Message 'Вход в VK не выполнен. Нажмите K и вставьте токен.' -DurationSeconds 4; return }
    if (-not $script:VkLoaded -and $script:Vk.Count -eq 0 -and -not $script:VkError) { Invoke-VkLoad }
    $script:InputBuffer = ''
    $line = Read-ConsolePrompt 'Поиск по списку VK (Enter - искать, пустой ввод - сбросить):'
    if ($null -eq $line) { return }
    $q = ([string]$line).Trim()
    if (-not $q -and -not $script:VkFilter) { return }
    Apply-VkFilter -Query $q
}

function Load-VkPlaylists {
    # Загружает список плейлистов пользователя VK (для окна плейлистов).
    param([switch]$Force)
    if ($script:VkPlaylistsLoading) { return }
    $script:VkPlaylistsError = ''
    if (-not $script:VkToken) {
        $script:VkPlaylistsError = 'Вход в VK не выполнен: нажмите K и вставьте токен.'
        $script:VkPlaylists = [System.Collections.Generic.List[object]]::new()
        $script:VkPlaylistsLoaded = $false
        return
    }
    if ($script:VkPlaylistsLoaded -and -not $Force) { return }
    $script:VkPlaylistsLoading = $true
    $script:RedrawRequested = $true
    try {
        $script:VkPlaylists = Get-VkPlaylists
        $script:VkPlaylistsLoaded = $true
    } catch {
        $script:VkPlaylistsLoaded = $false
        $script:VkPlaylists = [System.Collections.Generic.List[object]]::new()
        $em = [string]$_.Exception.Message
        if ($em -notmatch '^VK') { $em = 'VK: ' + $em }
        $script:VkPlaylistsError = $em
    } finally {
        $script:VkPlaylistsLoading = $false
        $script:RedrawRequested = $true
    }
}

function Load-VkPlaylistTracks {
    # Загружает треки выбранного плейлиста VK и показывает их в списке вкладки.
    param($Playlist, [switch]$KeepFilter)
    if ($null -eq $Playlist) { return $false }
    if (-not $script:VkToken) { Set-Message 'Вход в VK не выполнен. Нажмите K и вставьте токен.' -DurationSeconds 4; return $false }
    $title = [string]$Playlist.Title
    if (-not $title) { $title = 'плейлист' }
    $oldFilter = ''
    if ($KeepFilter) { $oldFilter = [string]$script:VkFilter }
    $script:VkPlaylistLoading = $true
    $script:VkPlaylistsError = ''
    Set-Message ('VK Музыка: загрузка плейлиста "' + $title + '"...') -DurationSeconds 15
    Show-DashboardNow
    try {
        $list = Get-VkAudioList -PlaylistId ([string]$Playlist.Id) -OwnerId ([string]$Playlist.OwnerId) -AccessKey ([string]$Playlist.AccessKey)
        $script:VkPlaylistActive = $Playlist
        $script:VkPlaylistTracks = $list
        $script:VkBaseList = $list
        $script:VkFilter = ''
        Set-VkDisplayedList $list
        if ($script:Tab -eq 'vk') { Set-Cursor 0; Set-ListTop 0 }
        if ($oldFilter) { Apply-VkFilter -Query $oldFilter -Silent }
        $n = $list.Count
        if ($n -eq 0) { Set-Message ('VK: плейлист "' + $title + '" пуст.') -DurationSeconds 4 }
        elseif ($script:VkFilter) { Set-Message ('VK: плейлист "' + $title + '": найдено ' + $script:Vk.Count + ' из ' + $n + '.') -DurationSeconds 4 }
        else { Set-Message ('VK: плейлист "' + $title + '" - треков: ' + $n + '.') -DurationSeconds 4 }
        return $true
    } catch {
        $em = [string]$_.Exception.Message
        if ($em -notmatch '^VK') { $em = 'VK: ' + $em }
        Set-Message $em -DurationSeconds 8 -IsError
        return $false
    } finally {
        $script:VkPlaylistLoading = $false
        $script:RedrawRequested = $true
    }
}

function Show-VkMainList {
    # Возвращает вкладку VK к своему полному списку аудио (сбрасывает плейлист и фильтр).
    if (-not $script:VkLoaded -and -not $script:VkLoading) {
        if ($script:VkToken) { Invoke-VkLoad }
        return
    }
    if (-not $script:VkLoaded) { return }
    $script:VkPlaylistActive = $null
    $script:VkPlaylistTracks = $null
    $script:VkFilter = ''
    $script:VkBaseList = $script:VkOwnList
    Set-VkDisplayedList $script:VkOwnList
    if ($script:Tab -eq 'vk') { Set-Cursor 0; Set-ListTop 0 }
    $n = 0; if ($null -ne $script:VkOwnList) { $n = $script:VkOwnList.Count }
    Set-Message ('VK: мой список - треков: ' + $n + '.') -DurationSeconds 3
    $script:RedrawRequested = $true
}
# ============================== «Моя волна» ==============================
# Бесконечная волна: сначала рекомендации VK (audio.getRecommendations),
# если метод недоступен или рекомендации закончились - перемешиваем свои треки VK.

function Stop-VkWaveState {
    $script:WaveActive = $false
    $script:WaveTrack = $null
    $script:WaveSkipAt = $null
    $script:WaveFailStreak = 0
    $script:WaveBag = [System.Collections.Generic.List[int]]::new()
    $script:WaveBagPos = 0
    $script:WaveLastPlayedKey = ''
    $script:WaveRecoPending = [System.Collections.Generic.List[object]]::new()
    $script:WaveRecoOffset = 0
    $script:WaveRecoFailed = $false
    $script:WaveRecoErr = ''
    $script:WaveSource = 'reco'
    $script:WaveSeen = @{}
}

function Get-VkActiveTrack {
    if ($script:CurrentSource -ne 'vk') { return $null }
    if ($script:WaveActive) { return $script:WaveTrack }
    if ($script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Vk.Count) { return $script:Vk[$script:CurrentIndex] }
    return $null
}

function Get-NextVkWaveTrack {
    # 1. Рекомендации VK, пока они доступны.
    if (-not $script:WaveRecoFailed) {
        while ($true) {
            if ($script:WaveRecoPending.Count -gt 0) {
                $t = $script:WaveRecoPending[0]
                $script:WaveRecoPending.RemoveAt(0)
                $key = "$($t.OwnerId)_$($t.Id)"
                if ($script:WaveSeen.ContainsKey($key)) { continue }
                $script:WaveSeen[$key] = $true
                $script:WaveSource = 'reco'
                return $t
            }
            if ($script:WaveRecoOffset -ge 200) { $script:WaveRecoFailed = $true; $script:WaveRecoErr = 'рекомендации закончились'; break }
            try {
                $resp = Get-VkRecommendations -Count 20 -Offset $script:WaveRecoOffset
                if ($null -eq $resp -or $resp.Items.Count -eq 0) { $script:WaveRecoFailed = $true; $script:WaveRecoErr = 'рекомендации закончились'; break }
                $script:WaveRecoOffset += $resp.Items.Count
                $script:WaveRecoPending = $resp.Items
            } catch {
                $script:WaveRecoFailed = $true
                $script:WaveRecoErr = $_.Exception.Message
                break
            }
        }
    }
    # 2. Запасной вариант: свои треки VK в случайном порядке, без повторов до конца круга.
    if ($script:Vk.Count -eq 0) { return $null }
    if ($script:WaveBagPos -ge $script:WaveBag.Count) {
        $bag = [System.Collections.Generic.List[int]]::new()
        for ($i = 0; $i -lt $script:Vk.Count; $i++) { $bag.Add($i) }
        for ($i = $bag.Count - 1; $i -gt 0; $i--) {
            $j = Get-Random -Minimum 0 -Maximum ($i + 1)
            $tmp = $bag[$i]; $bag[$i] = $bag[$j]; $bag[$j] = $tmp
        }
        # Трек, который реально играл последним, ставим в конец круга: так его не будет
        # ни в начале нового круга, ни сразу после битых треков, пропущенных в начале.
        if ($bag.Count -gt 1 -and $script:WaveLastPlayedKey) {
            for ($i = 0; $i -lt $bag.Count; $i++) {
                $k = "$($script:Vk[$bag[$i]].OwnerId)_$($script:Vk[$bag[$i]].Id)"
                if ($k -eq $script:WaveLastPlayedKey) {
                    if ($i -ne ($bag.Count - 1)) { $tmp = $bag[$i]; $bag[$i] = $bag[$bag.Count - 1]; $bag[$bag.Count - 1] = $tmp }
                    break
                }
            }
        }
        $script:WaveBag = $bag
        $script:WaveBagPos = 0
    }
    $idx = $script:WaveBag[$script:WaveBagPos]
    $script:WaveBagPos++
    $t = $script:Vk[$idx]
    $script:WaveSource = 'own'
    return $t
}

function Start-VkWaveTrack {
    param($Track)
    if ($null -eq $Track) { return }
    $script:WaveActive = $true
    $script:WaveSkipAt = $null
    Start-VkTrackObject -Track $Track -Index -1 -Wave $true
}

function Next-VkWaveTrack {
    $t = Get-NextVkWaveTrack
    if ($null -eq $t) { return $false }
    Start-VkWaveTrack $t
    return $true
}

function Start-VkWave {
    if (-not $script:VkToken) {
        Set-Message 'Вход в VK не выполнен. Нажмите K и вставьте токен.' -DurationSeconds 4
        return
    }
    if (-not $script:VkLoaded -and -not $script:VkError) { Invoke-VkLoad }
    Stop-VkWaveState
    $script:WaveActive = $true
    $script:InputBuffer = ''
    $started = Next-VkWaveTrack
    if (-not $started) {
        $script:WaveActive = $false
        $why = 'нет треков'
        if ($script:WaveRecoFailed -and $script:WaveRecoErr -and $script:Vk.Count -gt 0) { $why = 'рекомендации VK недоступны' }
        elseif ($script:WaveRecoFailed -and $script:WaveRecoErr) { $why = $script:WaveRecoErr }
        Set-Message ("Моя волна недоступна: " + $why + ".") -DurationSeconds 6 -IsError
        return
    }
    if ($script:State -ne 'failed') {
        if ($script:WaveSource -eq 'reco') {
            Set-Message 'Моя волна: играют рекомендации VK.' -DurationSeconds 3
        } else {
            Set-Message 'Моя волна: рекомендации VK недоступны - играю ваши треки вперемешку.' -DurationSeconds 6
        }
    }
}

function Invoke-StartWave {
    if ($script:Tab -ne 'vk') { Switch-Tab 'vk' }
    if (-not $script:VkToken) { Set-Message 'Вход в VK не выполнен. Нажмите K и вставьте токен.' -DurationSeconds 4; return }
    Start-VkWave
}

function Invoke-CoverStyleToggle {
    $cur = [string]$script:CoverStyle
    if ($cur -eq '3d') {
        $script:CoverStyle = 'art'
        Set-Message 'Стиль обложки: арт.' -DurationSeconds 2
    } elseif ($cur -eq 'art' -or $cur -eq 'pixel' -or $cur -eq 'cassette') {
        $script:CoverStyle = 'ascii'
        Set-Message 'Стиль обложки: ASCII.' -DurationSeconds 2
    } else {
        $script:CoverStyle = '3d'
        Set-Message 'Стиль обложки: 3D-обложка.' -DurationSeconds 2
    }
    $script:RedrawRequested = $true
}

# ============================== Сворачивание в трей (скрытые значки) ==============================

# Глобальные горячие клавиши (работают, даже когда окно свёрнуто в трей или не в фокусе).
# Alt+Space - пауза/продолжить, Alt+L - следующий, Alt+J - предыдущий, Alt+Up/Alt+Down - громкость,
# Alt+M - без звука, Alt+S - стоп, Alt+G - заново, Alt+T - окно/трей, Alt+C - стиль, Alt+W - волна.
function Get-HotkeyDefs {
    $alt = [uint32]0x0001
    return @(
        @{ Id = 1;  Mods = $alt; Vk = [uint32]0x20; Label = 'Alt+Space'; Menu = 'Пауза / Продолжить' },
        @{ Id = 2;  Mods = $alt; Vk = [uint32]0x4C; Label = 'Alt+L';     Menu = 'Следующий трек' },
        @{ Id = 3;  Mods = $alt; Vk = [uint32]0x4A; Label = 'Alt+J';     Menu = 'Предыдущий трек' },
        @{ Id = 4;  Mods = $alt; Vk = [uint32]0x26; Label = 'Alt+Up';    Menu = 'Громче (+1%)' },
        @{ Id = 5;  Mods = $alt; Vk = [uint32]0x28; Label = 'Alt+Down';  Menu = 'Тише (-1%)' },
        @{ Id = 6;  Mods = $alt; Vk = [uint32]0x4D; Label = 'Alt+M';     Menu = 'Без звука' },
        @{ Id = 7;  Mods = $alt; Vk = [uint32]0x53; Label = 'Alt+S';     Menu = 'Стоп' },
        @{ Id = 8;  Mods = $alt; Vk = [uint32]0x47; Label = 'Alt+G';     Menu = 'Заново' },
        @{ Id = 9;  Mods = $alt; Vk = [uint32]0x54; Label = 'Alt+T';     Menu = 'Показать окно' },
        @{ Id = 10; Mods = $alt; Vk = [uint32]0x43; Label = 'Alt+C';     Menu = 'Сменить стиль обложки' },
        @{ Id = 11; Mods = $alt; Vk = [uint32]0x57; Label = 'Alt+W';     Menu = 'Моя волна' }
    )
}

function Initialize-Hotkeys {
    # Регистрирует глобальные сочетания Alt+... через Win32 RegisterHotKey (скрытое окно + очередь сообщений).
    if ($script:HotkeysReady) { return }
    $script:HotkeysReady = $false
    $script:HotkeysRegistered = @()
    $script:HotkeysFailed = @()
    if (-not ('PsRadio.HotkeyNative' -as [type])) { return }
    try { [void][PsRadio.HotkeyNative]::EnsureWindow() } catch { return }
    foreach ($d in (Get-HotkeyDefs)) {
        $ok = $false
        try { $ok = [bool][PsRadio.HotkeyNative]::Register([int]$d.Id, [uint32]$d.Mods, [uint32]$d.Vk) } catch { $ok = $false }
        if ($ok) { $script:HotkeysRegistered += [string]$d.Label }
        else { $script:HotkeysFailed += [string]$d.Label }
    }
    $script:HotkeysReady = (@($script:HotkeysRegistered).Count -gt 0)
}

function Close-Hotkeys {
    $script:HotkeysReady = $false
    try { if ('PsRadio.HotkeyNative' -as [type]) { [PsRadio.HotkeyNative]::UnregisterAll() } } catch { }
    $script:HotkeysRegistered = @()
}

function Invoke-HotkeyAction {
    param([int]$Id)
    $script:RedrawRequested = $true
    switch ($Id) {
        1 { Invoke-PauseToggle }
        2 { Invoke-StepStation 1 }
        3 { Invoke-StepStation -1 }
        4 { Invoke-VolumeChange 1 }
        5 { Invoke-VolumeChange -1 }
        6 { Invoke-MuteToggle }
        7 { Invoke-Stop }
        8 { Invoke-Reconnect }
        9 { Invoke-TrayToggle }
        10 { Invoke-CoverStyleToggle }
        11 { if ($script:Tab -eq 'yandex') { Invoke-StartYandexWave } else { Invoke-StartWave } }
    }
    try { Update-TrayTooltip } catch { }
}

function Invoke-PendingHotkeys {
    # Разбирает накопленные сообщения WM_HOTKEY (вызывается в главном цикле после DoEvents).
    if (-not $script:HotkeysReady) { return }
    if (-not ('PsRadio.HotkeyNative' -as [type])) { return }
    $ids = $null
    try { $ids = [PsRadio.HotkeyNative]::Drain() } catch { return }
    if ($null -eq $ids -or $ids.Count -eq 0) { return }
    foreach ($hid in $ids) {
        try { Invoke-HotkeyAction -Id ([int]$hid) } catch { }
    }
}
function Update-TrayTooltip {
    # Подсказка значка в трее: текущий трек / состояние.
    if (-not $script:TrayIcon) { return }
    try {
        $tp = 'Плеер: ' + (Get-NowText)
        if ($tp.Length -gt 63) { $tp = $tp.Substring(0, 60) + '...' }
        $script:TrayIcon.Text = $tp
    } catch { }
}

function Initialize-Tray {
    # Создаёт значок в области уведомлений (скрыт, пока окно не свёрнуто в трей) и находит окно консоли.
    if ($script:TrayIcon) { return }
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    if (-not ('PsRadio.TrayNative' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
namespace PsRadio {
    public static class TrayNative {
        private delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
        [DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
        [DllImport("user32.dll")] public static extern IntPtr GetAncestor(IntPtr hWnd, uint gaFlags);
        [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
        [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
        [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);
        [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
        [DllImport("user32.dll")] public static extern IntPtr GetWindow(IntPtr hWnd, uint uCmd);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetClassName(IntPtr hWnd, StringBuilder sb, int max);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetWindowText(IntPtr hWnd, StringBuilder sb, int max);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetWindowTextLength(IntPtr hWnd);
        [DllImport("user32.dll")] private static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);
        private static string ClassOf(IntPtr h) {
            StringBuilder sb = new StringBuilder(256);
            GetClassName(h, sb, 256);
            return sb.ToString();
        }
        public static IntPtr GetRootWindow() {
            IntPtr h = GetConsoleWindow();
            if (h == IntPtr.Zero) return IntPtr.Zero;
            IntPtr r = GetAncestor(h, 2);
            if (r == IntPtr.Zero) r = GetAncestor(h, 3);
            if (r == IntPtr.Zero) r = h;
            return r;
        }
        public static IntPtr FindWindowForConsole(string title) {
            IntPtr r = GetRootWindow();
            if (r != IntPtr.Zero) {
                string cls = ClassOf(r);
                if (cls == "ConsoleWindowClass" || cls == "CASCADIA_HOSTING_WINDOW_CLASS") return r;
                if (IsWindowVisible(r) || IsIconic(r)) return r;
            }
            if (!string.IsNullOrEmpty(title)) {
                IntPtr found = IntPtr.Zero;
                EnumWindows(delegate(IntPtr h, IntPtr l) {
                    if (GetWindow(h, 4) != IntPtr.Zero) return true;
                    string cls = ClassOf(h);
                    if (cls != "CASCADIA_HOSTING_WINDOW_CLASS" && cls != "ApplicationFrameWindow") return true;
                    int len = GetWindowTextLength(h);
                    if (len <= 0) return true;
                    StringBuilder sb = new StringBuilder(len + 2);
                    GetWindowText(h, sb, sb.Capacity);
                    string t = sb.ToString();
                    if (t == title || t.StartsWith(title + " ") || t.StartsWith(title + " -") || t.Contains(title)) { found = h; return false; }
                    return true;
                }, IntPtr.Zero);
                if (found != IntPtr.Zero) return found;
            }
            return r;
        }
        public static void ShowRootWindow(IntPtr h) {
            if (h == IntPtr.Zero) return;
            ShowWindow(h, 9);
            ShowWindow(h, 5);
            SetForegroundWindow(h);
        }
    }
}
'@
    }
    if (-not ('PsRadio.HotkeyNative' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace PsRadio {
    // Глобальные горячие клавиши: скрытое окно принимает WM_HOTKEY и складывает id в очередь.
    public static class HotkeyNative {
        private const int WM_HOTKEY = 0x0312;
        private const uint MOD_NOREPEAT = 0x4000;
        private static HotkeyWindow _window;
        private static readonly System.Collections.Generic.List<int> _pending = new System.Collections.Generic.List<int>();
        private sealed class HotkeyWindow : System.Windows.Forms.NativeWindow {
            public HotkeyWindow() { CreateHandle(new System.Windows.Forms.CreateParams()); }
            protected override void WndProc(ref System.Windows.Forms.Message m) {
                if (m.Msg == WM_HOTKEY) {
                    lock (_pending) { _pending.Add(m.WParam.ToInt32()); }
                    return;
                }
                base.WndProc(ref m);
            }
            public void DisposeHandle() { try { DestroyHandle(); } catch { } }
        }
        [DllImport("user32.dll", SetLastError = true)] private static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);
        [DllImport("user32.dll", SetLastError = true)] private static extern bool UnregisterHotKey(IntPtr hWnd, int id);
        [DllImport("user32.dll", SetLastError = true)] private static extern bool PostMessage(IntPtr hWnd, int msg, IntPtr wParam, IntPtr lParam);
        public static IntPtr EnsureWindow() {
            if (_window == null || _window.Handle == IntPtr.Zero) { _window = new HotkeyWindow(); }
            return _window.Handle;
        }
        public static bool Register(int id, uint modifiers, uint vk) {
            IntPtr h = EnsureWindow();
            return RegisterHotKey(h, id, modifiers | MOD_NOREPEAT, vk);
        }
        public static void UnregisterAll() {
            if (_window == null) return;
            IntPtr h = _window.Handle;
            if (h != IntPtr.Zero) { for (int id = 1; id <= 32; id++) UnregisterHotKey(h, id); }
            _window.DisposeHandle();
            _window = null;
            lock (_pending) { _pending.Clear(); }
        }
        public static int[] Drain() {
            lock (_pending) { int[] a = _pending.ToArray(); _pending.Clear(); return a; }
        }
        // Тестовый хук: посылает WM_HOTKEY окну так же, как это делает система при нажатии сочетания.
        public static bool Simulate(int id) {
            IntPtr h = EnsureWindow();
            return PostMessage(h, WM_HOTKEY, new IntPtr(id), IntPtr.Zero);
        }
    }
}
'@ -ReferencedAssemblies @('System.Windows.Forms.dll', 'System.Drawing.dll')
    }
    # Пиксельная иконка 32x32 в стиле плеера (тёмный квадрат + виниловая пластинка).
    $bmp = New-Object System.Drawing.Bitmap(32, 32)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::FromArgb(255, 12, 12, 24))
    for ($by = 0; $by -lt 16; $by++) {
        for ($bx = 0; $bx -lt 16; $bx++) {
            $dx = $bx - 7.5; $dy = $by - 7.5; $d = [Math]::Sqrt($dx * $dx + $dy * $dy)
            $col = $null
            if ($d -le 1.7) { $col = @(8, 8, 16) }
            elseif ($d -le 3.3) { $col = @(250, 205, 80) }
            elseif ($d -le 5.4) { $col = @(96, 92, 156) }
            elseif ($d -le 6.4) { $col = @(58, 54, 102) }
            elseif ($d -le 7.5) { $col = @(150, 146, 210) }
            if ($col) {
                $br = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, [int]$col[0], [int]$col[1], [int]$col[2]))
                $g.FillRectangle($br, ($bx * 2), ($by * 2), 2, 2)
                $br.Dispose()
            }
        }
    }
    $g.Dispose()
    $hicon = $bmp.GetHicon()
    $icon = [System.Drawing.Icon]::FromHandle($hicon)
    $ni = New-Object System.Windows.Forms.NotifyIcon
    $ni.Icon = $icon
    $ni.Text = 'Плеер — музыка, VK и Яндекс Музыка'
    $menu = New-Object System.Windows.Forms.ContextMenuStrip
    # Команды для свёрнутого режима: управление плеером прямо из меню значка в трее.
    # Горячие клавиши (Alt+...) показаны справа от пунктов меню; работают глобально, в том числе из трея.
    $miShow = New-Object System.Windows.Forms.ToolStripMenuItem
    $miShow.Text = 'Показать окно'
    $miShow.ShortcutKeyDisplayString = 'Alt+T'
    $miShow.Add_Click({ Invoke-TrayShow })
    $miPause = New-Object System.Windows.Forms.ToolStripMenuItem
    $miPause.Text = 'Пауза / Продолжить'
    $miPause.ShortcutKeyDisplayString = 'Alt+Space'
    $miPause.Add_Click({ Invoke-PauseToggle; Update-TrayTooltip })
    $miNext = New-Object System.Windows.Forms.ToolStripMenuItem
    $miNext.Text = 'Следующий трек'
    $miNext.ShortcutKeyDisplayString = 'Alt+L'
    $miNext.Add_Click({ Invoke-StepStation 1; Update-TrayTooltip })
    $miPrev = New-Object System.Windows.Forms.ToolStripMenuItem
    $miPrev.Text = 'Предыдущий трек'
    $miPrev.ShortcutKeyDisplayString = 'Alt+J'
    $miPrev.Add_Click({ Invoke-StepStation -1; Update-TrayTooltip })
    $miStop = New-Object System.Windows.Forms.ToolStripMenuItem
    $miStop.Text = 'Стоп'
    $miStop.ShortcutKeyDisplayString = 'Alt+S'
    $miStop.Add_Click({ Invoke-Stop; Update-TrayTooltip })
    $miRestart = New-Object System.Windows.Forms.ToolStripMenuItem
    $miRestart.Text = 'Заново'
    $miRestart.ShortcutKeyDisplayString = 'Alt+G'
    $miRestart.Add_Click({ Invoke-Reconnect; Update-TrayTooltip })
    $miWave = New-Object System.Windows.Forms.ToolStripMenuItem
    $miWave.Text = 'Моя волна'
    $miWave.ShortcutKeyDisplayString = 'Alt+W'
    $miWave.Add_Click({ if ($script:Tab -eq 'yandex') { Invoke-StartYandexWave } else { Invoke-StartWave }; Update-TrayTooltip })
    $miVolUp = New-Object System.Windows.Forms.ToolStripMenuItem
    $miVolUp.Text = 'Громче (+1%)'
    $miVolUp.ShortcutKeyDisplayString = 'Alt+Up'
    $miVolUp.Add_Click({ Invoke-VolumeChange 1; Update-TrayTooltip })
    $miVolDown = New-Object System.Windows.Forms.ToolStripMenuItem
    $miVolDown.Text = 'Тише (-1%)'
    $miVolDown.ShortcutKeyDisplayString = 'Alt+Down'
    $miVolDown.Add_Click({ Invoke-VolumeChange -1; Update-TrayTooltip })
    $miMute = New-Object System.Windows.Forms.ToolStripMenuItem
    $miMute.Text = 'Без звука'
    $miMute.ShortcutKeyDisplayString = 'Alt+M'
    $miMute.Add_Click({ Invoke-MuteToggle; Update-TrayTooltip })
    $miStyle = New-Object System.Windows.Forms.ToolStripMenuItem
    $miStyle.Text = 'Сменить стиль обложки'
    $miStyle.ShortcutKeyDisplayString = 'Alt+C'
    $miStyle.Add_Click({ Invoke-CoverStyleToggle; Update-TrayTooltip })
    $miExit = New-Object System.Windows.Forms.ToolStripMenuItem
    $miExit.Text = 'Выход'
    $miExit.Add_Click({ $script:QuitRequested = $true })
    [void]$menu.Items.Add($miShow)
    [void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
    [void]$menu.Items.Add($miPause)
    [void]$menu.Items.Add($miNext)
    [void]$menu.Items.Add($miPrev)
    [void]$menu.Items.Add($miStop)
    [void]$menu.Items.Add($miRestart)
    [void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
    [void]$menu.Items.Add($miVolUp)
    [void]$menu.Items.Add($miVolDown)
    [void]$menu.Items.Add($miMute)
    [void]$menu.Items.Add($miWave)
    [void]$menu.Items.Add($miStyle)
    [void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
    [void]$menu.Items.Add($miExit)
    $script:TrayCommandItems = @($miPause, $miNext, $miPrev, $miStop, $miRestart, $miVolUp, $miVolDown, $miMute, $miWave, $miStyle)
    $ni.ContextMenuStrip = $menu
    $ni.Add_DoubleClick({ Invoke-TrayShow })
    $ni.Add_MouseClick({ param($snd, $ev) if ($ev.Button -eq [System.Windows.Forms.MouseButtons]::Left) { Invoke-TrayShow } })
    $script:TrayBitmap = $bmp
    $script:TrayHicon = $hicon
    $script:TrayIconImage = $icon
    $script:TrayMenu = $menu
    $script:TrayShowItem = $miShow
    $script:TrayExitItem = $miExit
    $script:TrayIcon = $ni
    $script:TrayHidden = $false
    $script:TrayTipShown = $false
    $script:TrayHwnd = [IntPtr]::Zero
    $script:TrayWatchAt = [DateTime]::MinValue
    $script:TrayTooltipAt = [DateTime]::MinValue
    try { $script:TrayHwnd = [PsRadio.TrayNative]::FindWindowForConsole([Console]::Title) } catch { $script:TrayHwnd = [IntPtr]::Zero }
    try { Initialize-Hotkeys } catch { }
}

function Invoke-TrayHide {
    # Сворачивает окно в трей: окно скрывается с панели задач, значок появляется в области уведомлений.
    if (-not $script:UseUi) { return }
    try {
        Initialize-Tray
        $script:TrayHidden = $true
        Update-TrayTooltip
        $script:TrayIcon.Visible = $true
        if ($script:TrayHwnd -and $script:TrayHwnd -ne [IntPtr]::Zero) { [void][PsRadio.TrayNative]::ShowWindow($script:TrayHwnd, 0) }
        if (-not $script:TrayTipShown -and -not $env:RADIO_TEST_TRAY_NOSHOW) {
            $script:TrayTipShown = $true
            try { $script:TrayIcon.ShowBalloonTip(5000, 'Плеер', 'Плеер свёрнут в трей. Alt+Space - пауза, Alt+L / Alt+J - трек, Alt+Up / Alt+Down - громкость, Alt+G - заново, Alt+W - волна, Alt+C - стиль, Alt+T - показать окно. Полный список - клавиша ? или F1 в окне плеера.', [System.Windows.Forms.ToolTipIcon]::Info) } catch { }
        }
    } catch {
        $script:TrayHidden = $false
    }
}

function Invoke-TrayShow {
    # Возвращает окно из трея.
    if (-not $script:TrayHidden) { return }
    $script:TrayHidden = $false
    try { if ($script:TrayIcon) { $script:TrayIcon.Visible = $false } } catch { }
    if (-not $env:RADIO_TEST_TRAY_NOSHOW) {
        try {
            if ($script:TrayHwnd -and $script:TrayHwnd -ne [IntPtr]::Zero) { [PsRadio.TrayNative]::ShowRootWindow($script:TrayHwnd) }
        } catch { }
    }
    $script:RedrawRequested = $true
    Set-Message 'Плеер развёрнут.' -DurationSeconds 2
}

function Invoke-TrayToggle {
    if ($script:TrayHidden) { Invoke-TrayShow } else { Invoke-TrayHide }
}

function Close-Tray {
    try { Close-Hotkeys } catch { }
    try {
        if ($script:TrayIcon) {
            $script:TrayIcon.Visible = $false
            $script:TrayIcon.Dispose()
        }
    } catch { }
    try { if ($script:TrayMenu) { $script:TrayMenu.Dispose() } } catch { }
    $script:TrayIcon = $null
    $script:TrayHidden = $false
}

function Invoke-VkLoad {
    param([switch]$KeepFilter)
    if (-not $script:VkToken) { $script:VkError = ''; return }
    $oldKey = ''
    if ($script:CurrentSource -eq 'vk' -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Vk.Count) {
        $oldKey = "$($script:Vk[$script:CurrentIndex].OwnerId)_$($script:Vk[$script:CurrentIndex].Id)"
    }
    $oldFilter = ''
    if ($KeepFilter) { $oldFilter = [string]$script:VkFilter }
    $script:VkLoading = $true
    $script:VkError = ''
    $script:Message = ''
    $script:MessageUntil = [DateTime]::MinValue
    Show-DashboardNow
    try {
        $list = Get-VkAudioList
        $script:VkOwnList = $list
        $script:VkBaseList = $list
        $script:VkPlaylistActive = $null
        $script:VkPlaylistTracks = $null
        $script:VkFilter = ''
        $script:Vk = $list
        $script:VkLoaded = $true
        $script:VkLoadedAt = Get-Date
        # Список изменился - запасной перемешанный набор для волны соберём заново.
        $script:WaveBag = [System.Collections.Generic.List[int]]::new()
        $script:WaveBagPos = 0
        $count = $list.Count
        if ($oldKey) {
            $found = -1
            for ($i = 0; $i -lt $count; $i++) {
                if ("$($list[$i].OwnerId)_$($list[$i].Id)" -eq $oldKey) { $found = $i; break }
            }
            if ($found -ge 0) {
                $script:CurrentIndex = $found
                if ($script:Tab -eq 'vk') { Set-Cursor $found } else { $script:VkCursor = $found }
            }
        }
        if ($script:Tab -eq 'vk') {
            if ($script:CursorIndex -ge $count) { Set-Cursor ([Math]::Max(0, $count - 1)) }
            if ($script:CursorIndex -lt 0) { Set-Cursor 0 }
        }
        if ($script:VkCursor -ge $count) { $script:VkCursor = [Math]::Max(0, $count - 1) }
        if ($script:VkCursor -lt 0) { $script:VkCursor = 0 }
        if ($oldFilter) { Apply-VkFilter -Query $oldFilter -Silent; $count = $script:Vk.Count }
        if ($script:VkFilter) { Set-Message ("VK: загружено треков - " + $script:VkBaseList.Count + ", найдено по запросу - " + $script:Vk.Count + ".") -DurationSeconds 3 }
        elseif ($count -eq 0) { Set-Message 'В списке VK нет аудио.' -DurationSeconds 4 }
        else { Set-Message "VK Музыка: загружено треков - $count." -DurationSeconds 3 }
    } catch {
        $script:VkError = $_.Exception.Message
        Set-Message ("VK Музыка: " + $script:VkError) -DurationSeconds 8 -IsError
    } finally {
        $script:VkLoading = $false
        $script:RedrawRequested = $true
    }
}

function Enter-VkTab {
    if ($script:VkToken -and -not $script:VkLoaded -and -not $script:VkError -and -not $script:VkLoading) {
        Invoke-VkLoad
    }
}

function Show-VkStatus {
    if ($script:VkToken) {
        Write-Output 'VK Музыка: токен сохранён (vk-token.txt). Запустите .\Radio.ps1 -Tab VK, чтобы загрузить список аудио.'
    } else {
        Write-Output 'VK Музыка: вход не выполнен. Как получить токен - см. VK-README.txt (вкладка VK Музыка, клавиша K).'
    }
}

function Test-VkHlsUrl {
    param([string]$Url)
    if (-not $Url) { return $false }
    $u = $null
    if ([Uri]::TryCreate($Url, [UriKind]::Absolute, [ref]$u)) {
        if ($u.AbsolutePath.ToLowerInvariant().EndsWith('.m3u8')) { return $true }
    }
    return ($Url -match '\.m3u8(\?|#|$)')
}

function Get-VkHttpBytes {
    param([string]$Url, [long]$RangeStart = -1, [long]$RangeEnd = -1)
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    try {
        $req = [System.Net.HttpWebRequest]::Create($Url)
        $req.Method = 'GET'
        $req.Timeout = 20000
        $req.ReadWriteTimeout = 20000
        $req.UserAgent = 'PsRadio/1.0'
        $req.Accept = '*/*'
        if ($RangeStart -ge 0 -and $RangeEnd -ge $RangeStart) { [void]$req.AddRange($RangeStart, $RangeEnd) }
        $resp = $req.GetResponse()
        try {
            $ms = New-Object System.IO.MemoryStream
            $stream = $resp.GetResponseStream()
            try { $stream.CopyTo($ms) } finally { $stream.Close() }
            return ,$ms.ToArray()
        } finally { $resp.Close() }
    } catch [System.Net.WebException] {
        $we = $_.Exception
        if ($we.Status -eq [System.Net.WebExceptionStatus]::Timeout) { throw 'VK не отвечает (превышено время ожидания).' }
        throw ('ошибка загрузки: ' + $we.Message)
    }
}

function Get-VkHttpText {
    param([string]$Url)
    $bytes = Get-VkHttpBytes -Url $Url
    return [System.Text.Encoding]::UTF8.GetString($bytes)
}

function ConvertFrom-VkHlsAttributes {
    param([string]$Line)
    $attrs = @{}
    $idx = $Line.IndexOf(':')
    if ($idx -lt 0) { return $attrs }
    $value = $Line.Substring($idx + 1)
    foreach ($m in [regex]::Matches($value, '([A-Z0-9-]+)=("[^"]*"|[^,]*)')) {
        $v = $m.Groups[2].Value
        if ($v.Length -ge 2 -and $v.StartsWith('"') -and $v.EndsWith('"')) { $v = $v.Substring(1, $v.Length - 2) }
        $attrs[$m.Groups[1].Value] = $v
    }
    return $attrs
}

function Get-VkHlsResources {
    param([string]$PlaylistUrl, [int]$Depth = 0)
    if ($Depth -gt 4) { throw 'HLS: слишком много вложенных плейлистов' }
    $text = Get-VkHttpText -Url $PlaylistUrl
    $baseUri = [Uri]::new($PlaylistUrl)
    $resources = [System.Collections.Generic.List[object]]::new()
    $variants = [System.Collections.Generic.List[object]]::new()
    $pendingBandwidth = -1
    $pendingRange = ''
    $rangeOffsets = @{}
    $currentKey = $null
    $currentMap = $null
    $mapPending = $false
    $mediaSequence = 0
    foreach ($rawLine in ($text -split "`r?`n")) {
        $line = $rawLine.Trim()
        if (-not $line) { continue }
        if ($line.StartsWith('#EXT-X-KEY')) {
            $a = ConvertFrom-VkHlsAttributes $line
            $method = ''
            if ($a.ContainsKey('METHOD')) { $method = ([string]$a['METHOD']).ToUpperInvariant() }
            if ($method -eq 'NONE') { $currentKey = $null; continue }
            if ($method -ne 'AES-128') { throw "HLS: неподдерживаемое шифрование ($method)" }
            if (-not $a.ContainsKey('URI')) { throw 'HLS: в EXT-X-KEY нет URI ключа' }
            $ivBytes = $null
            if ($a.ContainsKey('IV') -and $a['IV']) {
                $hex = ([string]$a['IV']) -replace '^0[xX]', ''
                if ($hex.Length -lt 32) { $hex = $hex.PadLeft(32, '0') }
                if ($hex.Length -gt 32) { $hex = $hex.Substring($hex.Length - 32) }
                $ivBytes = New-Object byte[] 16
                for ($bi = 0; $bi -lt 16; $bi++) { $ivBytes[$bi] = [Convert]::ToByte($hex.Substring($bi * 2, 2), 16) }
            }
            $currentKey = @{ Url = ([Uri]::new($baseUri, [string]$a['URI'])).AbsoluteUri; Iv = $ivBytes }
            continue
        }
        if ($line.StartsWith('#EXT-X-MEDIA-SEQUENCE')) {
            $val = $line.Substring($line.IndexOf(':') + 1).Trim()
            [void][int]::TryParse($val, [ref]$mediaSequence)
            continue
        }
        if ($line.StartsWith('#EXT-X-STREAM-INF')) {
            $a = ConvertFrom-VkHlsAttributes $line
            $bw = 0
            if ($a.ContainsKey('BANDWIDTH')) { [void][int]::TryParse([string]$a['BANDWIDTH'], [ref]$bw) }
            $pendingBandwidth = $bw
            continue
        }
        if ($line.StartsWith('#EXT-X-MAP')) {
            $a = ConvertFrom-VkHlsAttributes $line
            if (-not $a.ContainsKey('URI')) { continue }
            $mapUrl = ([Uri]::new($baseUri, [string]$a['URI'])).AbsoluteUri
            $mStart = -1; $mEnd = -1
            if ($a.ContainsKey('BYTERANGE') -and $a['BYTERANGE']) {
                $mp = ([string]$a['BYTERANGE']) -split '@', 2
                $mlen = 0; [void][int]::TryParse($mp[0], [ref]$mlen)
                $moff = 0
                if ($mp.Length -gt 1 -and $mp[1]) { [void][int]::TryParse($mp[1], [ref]$moff) }
                elseif ($rangeOffsets.ContainsKey($mapUrl)) { $moff = [int]$rangeOffsets[$mapUrl] }
                $mStart = $moff; $mEnd = $moff + $mlen - 1
                $rangeOffsets[$mapUrl] = $moff + $mlen
            }
            $mapKeyUrl = ''
            $mapIv = $null
            if ($currentKey -and $currentKey.Iv) { $mapKeyUrl = $currentKey.Url; $mapIv = $currentKey.Iv }
            $currentMap = @{ Url = $mapUrl; Start = $mStart; End = $mEnd; KeyUrl = $mapKeyUrl; Iv = $mapIv; IsMap = $true }
            $mapPending = $true
            continue
        }
        if ($line.StartsWith('#EXT-X-BYTERANGE')) {
            $pendingRange = $line.Substring($line.IndexOf(':') + 1).Trim()
            continue
        }
        if ($line.StartsWith('#')) { continue }
        $resUrl = ([Uri]::new($baseUri, $line)).AbsoluteUri
        if ($pendingBandwidth -ge 0) {
            $variants.Add(@{ Bandwidth = $pendingBandwidth; Url = $resUrl })
            $pendingBandwidth = -1
            $pendingRange = ''
            continue
        }
        $bStart = -1; $bEnd = -1
        if ($pendingRange) {
            $parts = $pendingRange -split '@', 2
            $len = 0; [void][int]::TryParse($parts[0], [ref]$len)
            $off = 0
            if ($parts.Length -gt 1 -and $parts[1]) { [void][int]::TryParse($parts[1], [ref]$off) }
            elseif ($rangeOffsets.ContainsKey($resUrl)) { $off = [int]$rangeOffsets[$resUrl] }
            $bStart = $off; $bEnd = $off + $len - 1
            $rangeOffsets[$resUrl] = $off + $len
            $pendingRange = ''
        }
        if ($currentMap -and $mapPending) {
            $resources.Add($currentMap)
            $mapPending = $false
        }
        $segKeyUrl = ''
        $segIv = $null
        if ($currentKey) {
            $segKeyUrl = $currentKey.Url
            if ($currentKey.Iv) { $segIv = $currentKey.Iv }
            else {
                $segIv = New-Object byte[] 16
                $seq = [long]$mediaSequence
                for ($bi = 15; $bi -ge 0 -and $seq -gt 0; $bi--) { $segIv[$bi] = [byte]($seq -band 0xFF); $seq = $seq -shr 8 }
            }
        }
        $resources.Add(@{ Url = $resUrl; Start = $bStart; End = $bEnd; KeyUrl = $segKeyUrl; Iv = $segIv; IsMap = $false })
        $mediaSequence++
    }
    if ($variants.Count -gt 0) {
        $best = $variants[0]
        foreach ($v in $variants) { if ($v.Bandwidth -gt $best.Bandwidth) { $best = $v } }
        $inner = Get-VkHlsResources -PlaylistUrl $best.Url -Depth ($Depth + 1)
        return ,$inner
    }
    return ,$resources
}

function Unprotect-VkHlsSegment {
    param([byte[]]$Data, [byte[]]$Key, [byte[]]$Iv)
    $aes = [System.Security.Cryptography.Aes]::Create()
    try {
        $aes.Mode = [System.Security.Cryptography.CipherMode]::CBC
        $aes.Padding = [System.Security.Cryptography.PaddingMode]::PKCS7
        $aes.Key = $Key
        $aes.IV = $Iv
        $dec = $aes.CreateDecryptor()
        try {
            $out = $dec.TransformFinalBlock($Data, 0, $Data.Length)
            return ,$out
        } finally { $dec.Dispose() }
    } finally { $aes.Dispose() }
}

function Show-DashboardNow {
    # Прямая перерисовка основной панели для статусов загрузки. В режиме текста песни её рисовать нельзя:
    # иначе поверх текста остаются артефакты (подсказки, полоса "--:--", меню). В этом режиме просто
    # просим главный цикл перерисовать экран текста.
    if (-not $script:UseUi) { return }
    if ($script:LyricsMode) { $script:RedrawRequested = $true; return }
    try { Draw-Dashboard } catch { }
}
function Update-VkProgressDisplay {
    if ($script:UseUi) {
        # В режиме текста песни не трогаем нижнюю строку (там подсказка/сообщение экрана текста).
        if ($script:LyricsMode) { return }
        try {
            $si = Get-StatusInfo
            Write-Cell ($script:DrawH - 1) $si.Text $si.Color
        } catch { }
    }
}

function Save-VkHlsToFile {
    param([string]$Url, [string]$OutBase)
    if (-not $script:VkHlsCacheDir) { $script:VkHlsCacheDir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioVkCache' }
    if (-not (Test-Path -LiteralPath $script:VkHlsCacheDir)) { [void](New-Item -ItemType Directory -Path $script:VkHlsCacheDir -Force -ErrorAction Stop) }
    $resources = Get-VkHlsResources -PlaylistUrl $Url
    if ($resources.Count -eq 0) { throw 'HLS: плейлист не содержит сегментов' }
    $ext = '.ts'
    foreach ($r in $resources) { if ($r.IsMap) { $ext = '.mp4'; break } }
    $finalPath = $OutBase + $ext
    $tmpPath = $finalPath + '.part'
    $keys = @{}
    $total = $resources.Count
    $done = 0
    $fs = [IO.File]::Open($tmpPath, [IO.FileMode]::Create, [IO.FileAccess]::Write)
    try {
        foreach ($r in $resources) {
            $rs = -1; $re = -1
            if ($r.Start -ge 0) { $rs = [long]$r.Start; $re = [long]$r.End }
            $bytes = Get-VkHttpBytes -Url $r.Url -RangeStart $rs -RangeEnd $re
            if ($r.KeyUrl) {
                if (-not $keys.ContainsKey($r.KeyUrl)) { $keys[$r.KeyUrl] = Get-VkHttpBytes -Url $r.KeyUrl }
                $keyBytes = [byte[]]$keys[$r.KeyUrl]
                if ($keyBytes.Length -ne 16) { throw 'HLS: ключ шифрования неверной длины' }
                $bytes = Unprotect-VkHlsSegment -Data $bytes -Key $keyBytes -Iv ([byte[]]$r.Iv)
            }
            $fs.Write($bytes, 0, $bytes.Length)
            $done++
            $pct = [int](100 * $done / $total)
            if ($pct -ne $script:VkPrepPercent) {
                $script:VkPrepPercent = $pct
                Update-VkProgressDisplay
            }
        }
    } catch {
        try { $fs.Close() } catch { }
        try { Remove-Item -LiteralPath $tmpPath -Force -ErrorAction SilentlyContinue } catch { }
        throw
    }
    $fs.Close()
    try { if (Test-Path -LiteralPath $finalPath) { Remove-Item -LiteralPath $finalPath -Force -ErrorAction SilentlyContinue } } catch { }
    Move-Item -LiteralPath $tmpPath -Destination $finalPath -Force
    return $finalPath
}

function Start-VkTrackObject {
    param($Track, [int]$Index, [bool]$Wave)
    if ($null -eq $Track) { return }
    $now = Get-Date
    $script:CurrentSource = 'vk'
    if ($Wave) {
        $script:WaveTrack = $Track
        $script:CurrentIndex = -1
    } else {
        $script:CurrentIndex = $Index
        $script:VkCursor = $Index
        if ($script:Tab -eq 'vk') { $script:CursorIndex = $Index }
    }
    $script:VkPlayingKey = ([string]$Track.OwnerId + '_' + [string]$Track.Id)
    $script:InputBuffer = ''
    $script:ReconnectAttempts = 0
    $script:ReconnectAt = $null
    $script:FailedReason = ''
    $script:State = 'starting'
    $script:StateSince = $now
    $script:LastPos = -1.0
    $script:LastPosChange = $now
    $script:PlayStartedAt = $now
    $script:MusicTagLabel = ''
    $script:TrackDuration = 0.0
    if ($script:LyricsMode) { $script:LyricsNeedClear = $true }
    if ($Track.Duration -gt 0) { $script:TrackDuration = [double]$Track.Duration }
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    $playTarget = [string]$Track.Url
    if (Test-VkHlsUrl $playTarget) {
        # VK отдаёт треки в HLS (index.m3u8, AES-128): WMP такое не играет напрямую,
        # поэтому скачиваем и расшифровываем поток в локальный файл (с кэшем на 2 часа).
        if (-not $script:VkHlsCacheDir) { $script:VkHlsCacheDir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioVkCache' }
        $cacheBase = Join-Path $script:VkHlsCacheDir ("vk_{0}_{1}" -f $Track.OwnerId, $Track.Id)
        $cached = ''
        foreach ($cext in @('.ts', '.mp4')) {
            $cand = $cacheBase + $cext
            if (Test-Path -LiteralPath $cand) {
                try {
                    $fi = Get-Item -LiteralPath $cand
                    if ($fi.Length -gt 0 -and ((Get-Date) - $fi.LastWriteTime).TotalHours -lt 2) { $cached = $cand; break }
                } catch { }
            }
        }
        if ($cached) {
            $playTarget = $cached
        } else {
            $script:Message = ''
            $script:MessageUntil = [DateTime]::MinValue
            $script:VkPreparing = $true
            $script:VkPrepPercent = 0
            Update-VkProgressDisplay
            try {
                $playTarget = Save-VkHlsToFile -Url $playTarget -OutBase $cacheBase
            } catch {
                $script:VkPreparing = $false
                Handle-VkFailure 'не удалось загрузить поток'
                Set-Message ("VK: " + $_.Exception.Message) -DurationSeconds 8 -IsError
                return
            }
            $script:VkPreparing = $false
            $script:RedrawRequested = $true
        }
        $now = Get-Date
    }
    $script:State = 'starting'
    $script:StateSince = $now
    $script:LastPos = -1.0
    $script:LastPosChange = $now
    $script:PlayStartedAt = $now
    try {
        $script:Wmp.URL = $playTarget
        $script:Wmp.controls.play()
    } catch {
        Handle-VkFailure 'ошибка запуска трека'
    }
}

function Start-VkPlayback {
    param([int]$Index)
    if ($script:Vk.Count -eq 0) { return }
    if ($Index -lt 0 -or $Index -ge $script:Vk.Count) { return }
    if ($script:WaveActive) { Stop-VkWaveState }
    $track = $script:Vk[$Index]
    Start-VkTrackObject -Track $track -Index $Index -Wave $false
}

function Handle-VkFailure {
    param([string]$Reason)
    $now = Get-Date
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    $script:State = 'failed'
    $script:StateSince = $now
    $script:FailedReason = $Reason
    $script:ReconnectAttempts = 0
    $script:ReconnectAt = $null
    # Чтобы сообщение об ошибке сразу было видно в строке состояния, а не пряталось за подсказкой.
    if (-not $script:MessageIsError) { $script:MessageUntil = [DateTime]::MinValue }
    # В режиме волны неудачный трек пропускаем (до трёх попыток подряд).
    if ($script:WaveActive -and $script:CurrentSource -eq 'vk') {
        $script:WaveFailStreak++
        if ($script:WaveFailStreak -lt 3) { $script:WaveSkipAt = $now.AddMilliseconds(1500) }
        else { $script:WaveSkipAt = $null }
    }
}

function Advance-VkTrack {
    $mode = [string]$script:RepeatMode
    if ($script:WaveActive) {
        if ($mode -eq 'one' -and $script:WaveTrack) {
            $script:WaveFailStreak = 0
            $script:WaveSkipAt = $null
            Start-VkWaveTrack $script:WaveTrack
            return
        }
        if (-not (Next-VkWaveTrack)) {
            $script:WaveActive = $false
            Handle-VkFailure 'нет треков для волны'
        }
        return
    }
    if ($script:Vk.Count -eq 0) { Handle-VkFailure 'список VK пуст'; return }
    if ($mode -eq 'one' -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Vk.Count) {
        Start-VkPlayback $script:CurrentIndex
        return
    }
    if ([bool]$script:ShuffleMode -and $script:Vk.Count -gt 1) {
        $next = Get-ShuffleNextIndex -Tag 'vk' -Count $script:Vk.Count -Current $script:CurrentIndex -Auto
        if ($next -lt 0) { Complete-ListEnd; return }
        Start-VkPlayback $next
        return
    }
    $next = $script:CurrentIndex + 1
    if ($next -ge $script:Vk.Count) {
        if ($mode -eq 'off') { Complete-ListEnd; return }
        $next = 0
    }
    if ($next -lt 0) { $next = 0 }
    Start-VkPlayback $next
}

function Update-VkPlayer {
    $now = Get-Date
    $state = $script:State
    # «Моя волна»: пропускаем трек, который не удалось воспроизвести.
    if ($state -eq 'failed' -and $script:WaveActive -and $script:WaveTrack -and $script:WaveSkipAt -and $now -ge $script:WaveSkipAt) {
        $script:WaveSkipAt = $null
        $script:Message = ''
        $script:MessageUntil = [DateTime]::MinValue
        if (-not (Next-VkWaveTrack)) {
            $script:WaveActive = $false
            Set-Message 'Волна: не удалось подобрать следующий трек.' -DurationSeconds 6 -IsError
        }
        return
    }
    $ps = Get-WmpPlayState
    if ($state -eq 'playing') {
        if ($ps -eq 3) {
            if ($script:WaveActive -and $script:WaveFailStreak -gt 0) { $script:WaveFailStreak = 0; $script:WaveSkipAt = $null }
            if ($script:WaveActive -and $script:WaveTrack) {
                $wk = "$($script:WaveTrack.OwnerId)_$($script:WaveTrack.Id)"
                if ($script:WaveLastPlayedKey -ne $wk) { $script:WaveLastPlayedKey = $wk }
            }
            try { $d = [double]$script:Wmp.currentMedia.duration; if ($d -gt 0) { $script:TrackDuration = $d } } catch { }
            $pos = -1.0
            try { $pos = [double]$script:Wmp.controls.currentPosition } catch { }
            if ($pos -gt $script:LastPos + 0.05) {
                $script:LastPos = $pos
                $script:LastPosChange = $now
            } elseif (($now - $script:LastPosChange).TotalSeconds -gt $script:StallTimeout) {
                Handle-VkFailure 'нет данных'
                return
            }
        }
        elseif ($ps -eq 2) {
            if (($now - $script:StateSince).TotalSeconds -gt 1.0) { $script:State = 'paused'; $script:StateSince = $now }
        }
        elseif ($ps -eq 1 -or $ps -eq 8) {
            Advance-VkTrack
        }
        elseif ($ps -eq 6 -or $ps -eq 7 -or $ps -eq 9) {
            $script:State = 'buffering'
            $script:StateSince = $now
            $script:LastPos = -1.0
        }
        else {
            Handle-VkFailure 'поток завершён'
        }
    }
    elseif ($state -eq 'starting' -or $state -eq 'buffering') {
        if ($ps -eq 3) {
            $script:State = 'playing'; $script:StateSince = $now; $script:PlayStartedAt = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
            if ($script:WaveActive -and $script:WaveFailStreak -gt 0) { $script:WaveFailStreak = 0; $script:WaveSkipAt = $null }
            if ($script:WaveActive -and $script:WaveTrack) { $script:WaveLastPlayedKey = "$($script:WaveTrack.OwnerId)_$($script:WaveTrack.Id)" }
            try { $d = [double]$script:Wmp.currentMedia.duration; if ($d -gt 0) { $script:TrackDuration = $d } } catch { }
        }
        elseif ($ps -eq 2) { $script:State = 'paused'; $script:StateSince = $now }
        elseif ($ps -eq 8) { Advance-VkTrack }
        elseif ($ps -eq 9 -or $ps -eq 7 -or $ps -eq 6) {
            if (($now - $script:StateSince).TotalSeconds -gt $script:ConnectTimeout) { Handle-VkFailure 'истекло время ожидания' }
        }
        elseif (($now - $script:StateSince).TotalSeconds -ge 1.2) {
            Handle-VkFailure 'трек недоступен'
        }
    }
    elseif ($state -eq 'paused') {
        if ($ps -eq 3) {
            $script:State = 'playing'; $script:StateSince = $now; $script:PlayStartedAt = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
        }
        elseif ($ps -eq 1 -or $ps -eq 8) {
            Advance-VkTrack
        }
    }
}

function Read-ConsolePrompt {
    param([string]$PromptText)
    $prompt = ' ' + $PromptText + ' '
    $line = $null
    if ($script:UseUi) {
        # Ввод строки вручную через ReadKey: надёжно работает вместе с основным циклом
        # (тоже ReadKey) и TreatControlCAsInput, поддерживает Backspace, Esc и вставку.
        $chars = New-Object System.Collections.Generic.List[char]
        $redrawPrompt = {
            try {
                $ww = [Console]::WindowWidth; $wh = [Console]::WindowHeight
                if ($ww -lt 4 -or $wh -lt 1) { return }
                $maxW = [Math]::Max(1, $ww - 1)
                $text = -join $chars.ToArray()
                $avail = [Math]::Max(1, $maxW - $prompt.Length)
                if ($text.Length -gt $avail) { $text = $text.Substring($text.Length - $avail) }
                $full = $prompt + $text
                if ($full.Length -gt $maxW) { $full = $full.Substring(0, $maxW) }
                [Console]::SetCursorPosition(0, $wh - 1)
                [Console]::ResetColor()
                [Console]::ForegroundColor = [ConsoleColor]::White
                [Console]::Write($full.PadRight($maxW))
                $cx = [Math]::Min($ww - 2, $prompt.Length + $text.Length)
                if ($cx -lt 0) { $cx = 0 }
                [Console]::SetCursorPosition($cx, $wh - 1)
            } catch { }
        }
        try { [Console]::CursorVisible = $true } catch { }
        & $redrawPrompt
        while ($true) {
            $ev = $null
            try { $ev = Get-ConsoleInputEvent } catch { $ev = $null }
            if ($null -eq $ev) { Start-Sleep -Milliseconds 15; continue }
            if ($ev.Kind -ne 'key') { continue }
            $ki = $ev.Key
            if ($ki.Key -eq [ConsoleKey]::Enter) { $line = -join $chars.ToArray(); break }
            if ($ki.Key -eq [ConsoleKey]::Escape) { $line = $null; break }
            if ($ki.Key -eq [ConsoleKey]::Backspace) {
                if ($chars.Count -gt 0) { $chars.RemoveAt($chars.Count - 1) }
                & $redrawPrompt
                continue
            }
            $kc = $ki.KeyChar
            if ($kc -and [int]$kc -ge 32 -and [int]$kc -ne 127) {
                $chars.Add($kc)
                & $redrawPrompt
            }
        }
        try { [Console]::CursorVisible = $false } catch { }
        $script:RedrawRequested = $true
        return $line
    }
    Write-Output $PromptText
    try { $line = [Console]::ReadLine() } catch { $line = $null }
    return $line
}

function Open-UrlInBrowser {
    param([string]$Url)
    if (-not $Url) { return $false }
    try {
        $logPath = [string]$env:RADIO_OPEN_URL_LOG
        if ($logPath) { Add-Content -LiteralPath $logPath -Value $Url -Encoding UTF8; return $true }
        Start-Process -FilePath $Url | Out-Null
        return $true
    } catch { return $false }
}

function Split-AuthText {
    param([string]$Text, [int]$Width)
    $res = New-Object System.Collections.Generic.List[string]
    if ($Width -lt 4) { $Width = 4 }
    if ($null -eq $Text) { $Text = '' }
    foreach ($rawLine in ([string]$Text -split "`r?`n")) {
        $s = [string]$rawLine
        if ($s.Length -le $Width) { $res.Add($s); continue }
        $pos = 0
        while ($pos -lt $s.Length) {
            $len = [Math]::Min($Width, $s.Length - $pos)
            if (($pos + $len) -lt $s.Length) {
                $sp = $s.LastIndexOf(' ', $pos + $len - 1)
                if ($sp -gt $pos) { $len = $sp - $pos + 1 }
            }
            $piece = $s.Substring($pos, $len).TrimEnd()
            $res.Add($piece)
            $pos += $len
        }
    }
    return ,$res
}

function Show-AuthPanel {
    # Рамка-инструкция по центру экрана (как в примере): шаги входа, статус ожидания и подсказка клавиш.
    param([string]$Title, [string[]]$Lines, [string]$Status = '', [string]$StatusColor = 'Yellow', [string]$Hotkeys = '')
    try { $ww = [Console]::WindowWidth; $wh = [Console]::WindowHeight } catch { return }
    if ($ww -lt 24 -or $wh -lt 8) { return }
    $boxW = [Math]::Min(84, $ww - 2)
    if ($boxW -lt 20) { $boxW = [Math]::Max(12, $ww - 2) }
    $innerW = $boxW - 4
    $body = New-Object System.Collections.Generic.List[string]
    if ($Lines) {
        foreach ($ln in $Lines) {
            $parts = Split-AuthText -Text ([string]$ln) -Width $innerW
            foreach ($p in $parts) { $body.Add([string]$p) }
        }
    }
    $rowsCount = 1 + $body.Count + 1 + 1 + 1 + 1 + 1 + 1
    $top = [int][Math]::Floor(($wh - $rowsCount) / 2)
    if ($top -lt 0) { $top = 0 }
    $left = [int][Math]::Floor(($ww - $boxW) / 2)
    if ($left -lt 0) { $left = 0 }
    $t = ' ' + $Title + ' '
    if ($t.Length -gt ($boxW - 2)) { $t = $t.Substring(0, [Math]::Max(0, $boxW - 2)) }
    $topLine = '+' + $t + ('-' * [Math]::Max(0, $boxW - 2 - $t.Length)) + '+'
    $bottomLine = '+' + ('-' * ($boxW - 2)) + '+'
    $writeRow = {
        param([int]$r, [string]$txt, [string]$color)
        if ($txt.Length -lt $boxW) { $txt = $txt.PadRight($boxW) }
        if ($txt.Length -gt $boxW) { $txt = $txt.Substring(0, $boxW) }
        try {
            [Console]::SetCursorPosition($left, $r)
            [Console]::ResetColor()
            [Console]::ForegroundColor = [ConsoleColor]$color
            [Console]::Write($txt)
            [Console]::ResetColor()
        } catch { }
    }
    $row = $top
    & $writeRow $row $topLine 'Cyan'; $row++
    foreach ($b in $body) { & $writeRow $row ('| ' + ([string]$b).PadRight($innerW) + ' |') 'Gray'; $row++ }
    & $writeRow $row ('| ' + (' ' * $innerW) + ' |') 'Gray'; $row++
    $st = [string]$Status
    if ($st.Length -gt $innerW) { $st = $st.Substring(0, [Math]::Max(0, $innerW - 3)) + '...' }
    & $writeRow $row ('| ' + $st.PadRight($innerW) + ' |') $StatusColor; $row++
    & $writeRow $row ('| ' + (' ' * $innerW) + ' |') 'Gray'; $row++
    $hk = [string]$Hotkeys
    if ($hk.Length -gt $innerW) { $hk = $hk.Substring(0, $innerW) }
    & $writeRow $row ('| ' + $hk.PadRight($innerW) + ' |') 'DarkGray'; $row++
    & $writeRow $row ('| ' + (' ' * $innerW) + ' |') 'Gray'; $row++
    & $writeRow $row $bottomLine 'Cyan'
    $script:AuthPanelRect = @{ Left = $left; Top = $top; Width = $boxW; Height = $rowsCount }
}

function Show-KeyHelp {
    # Полная справка по клавишам и сочетаниям (F1 или ?): прокручивается стрелками/PgUp/PgDn, закрывается Esc/Enter/F1/?.
    try { $ww = [Console]::WindowWidth; $wh = [Console]::WindowHeight } catch { return }
    if ($ww -lt 20 -or $wh -lt 6) { return }
    $w = [Math]::Max(10, $ww - 1)
    $raw = @(
        'СПРАВКА: КЛАВИШИ, СОЧЕТАНИЯ И ДЕЙСТВИЯ',
        '',
        'ОСНОВНОЕ ОКНО',
        '  Tab                      - сменить вкладку (Плейлист / VK Музыка / Яндекс Музыка)',
        '  Enter                    - играть выбранный трек',
        '  цифры + Enter            - играть трек по номеру (Backspace - стереть)',
        '  <- / ->  (N / P)         - предыдущий / следующий трек',
        '  Esc                      - стоп (если играет) / выход (если остановлено); в тексте - назад',
        '  Вверх / Вниз  (+ / -)    - громкость +/-1%',
        '  Alt + колесо мыши        - громкость +/-5% (колесо вверх - громче, вниз - тише)',
        '  Колесо мыши              - прокрутка списка (ровно один трек за щелчок)',
        '  Пробел                   - пауза / продолжить',
        '  S / R                    - стоп / заново (перезапуск текущего трека)',
        '  M                        - без звука',
        '  E / Z                    - повтор (весь список -> один -> выкл) / перемешивание',
        '  W                        - «Моя волна» (VK или Яндекс Музыка)',
        '  F или /                  - поиск (VK - по своему списку, Яндекс - по каталогу)',
        '  B                        - окно ваших плейлистов (VK / Яндекс)',
        '  K                        - вход в аккаунт: Enter - браузер, Tab - токен, Esc - отмена',
        '  C                        - стиль обложки (3D-обложка -> арт -> ASCII)',
        '  L                        - режим текста песни (L или Esc - выход)',
        '  O                        - открыть папку с музыкой',
        '  F5                       - обновить список / плейлист / поиск / "Мне нравится"',
        '  T                        - свернуть в трей / показать окно',
        '  Q или Ctrl+C             - выход',
        '  F1 или ?                 - эта справка (буквы работают и в русской раскладке)',
        '',
        'ОКНО ПЛЕЙЛИСТОВ (B)',
        '  Вверх / Вниз, PgUp/PgDn, колесо мыши - выбор плейлиста',
        '  Enter - открыть; F5 - обновить; Esc или B - закрыть',
        '',
        'ОКНО ВХОДА В АККАУНТ (K)',
        '  Enter - открыть браузер со страницей входа / получения токена',
        '  Tab   - вставить токен вручную; Esc - отмена',
        '',
        'ТЕКСТ ПЕСНИ (L)',
        '  Пробел - пауза; <- / -> - трек; +/- - громкость; T - трей; Q - выход; L/Esc - назад',
        '',
        'ГЛОБАЛЬНЫЕ ГОРЯЧИЕ КЛАВИШИ (работают всегда, в том числе из трея)',
        '  Alt+Space - пауза/продолжить; Alt+L - следующий; Alt+J - предыдущий',
        '  Alt+Up / Alt+Down - громкость +/-1%; Alt+M - без звука; Alt+S - стоп',
        '  Alt+G - заново; Alt+T - показать окно/трей; Alt+C - стиль; Alt+W - волна',
        '',
        'ТРЕЙ (значок в области уведомлений)',
        '  Левый клик или двойной клик - показать окно; правый клик - меню команд.',
        '  Пункты меню: Показать окно (Alt+T), Пауза/Продолжить (Alt+Space), Следующий (Alt+L),',
        '  Предыдущий (Alt+J), Стоп (Alt+S), Заново (Alt+G), Громче (+1%) (Alt+Up),',
        '  Тише (-1%) (Alt+Down), Без звука (Alt+M), Моя волна (Alt+W),',
        '  Сменить стиль обложки (Alt+C), Выход.',
        '  Справа от пунктов меню показаны соответствующие сочетания Alt+...'
    )
    $lines = New-Object System.Collections.Generic.List[string]
    foreach ($ln in $raw) {
        $parts = Split-AuthText -Text ([string]$ln) -Width $w
        foreach ($p in $parts) { $lines.Add([string]$p) }
    }
    $total = $lines.Count
    $view = [Math]::Max(1, $wh - 2)
    $top = 0
    $writeRow = {
        param([int]$r, [string]$txt, [string]$color)
        if ($txt.Length -lt $w) { $txt = $txt.PadRight($w) }
        if ($txt.Length -gt $w) { $txt = $txt.Substring(0, $w) }
        try {
            [Console]::SetCursorPosition(0, $r)
            [Console]::ResetColor()
            [Console]::ForegroundColor = [ConsoleColor]$color
            [Console]::Write($txt)
            [Console]::ResetColor()
        } catch { }
    }
    $draw = {
        & $writeRow 0 ' СПРАВКА ПО КЛАВИШАМ И СОЧЕТАНИЯМ КЛАВИШ' 'Cyan'
        for ($r = 1; $r -le $view; $r++) {
            $idx = $top + $r - 1
            if ($idx -ge 0 -and $idx -lt $total) {
                $t = [string]$lines[$idx]
                $col = 'Gray'
                if ($t.Length -gt 0 -and -not $t.StartsWith(' ')) { $col = 'Yellow' }
                & $writeRow $r $t $col
            } else { & $writeRow $r '' 'Gray' }
        }
        $from = 0; if ($total -gt 0) { $from = $top + 1 }
        $to = [Math]::Min($total, $top + $view)
        $foot = ' Вверх/Вниз/PgUp/PgDn - прокрутка | Esc/Enter/F1/? - закрыть | строки ' + $from + '-' + $to + ' из ' + $total
        & $writeRow ($wh - 1) $foot 'DarkGray'
    }
    try { [Console]::Clear() } catch { }
    $script:CoverSixelRect = ''
    $script:CoverSixelRectInfo = $null
    & $draw
    while ($true) {
        $ev = $null
        try { $ev = Get-ConsoleInputEvent } catch { $ev = $null }
        if ($null -eq $ev) { Start-Sleep -Milliseconds 25; continue }
        if ($ev.Kind -ne 'key') { continue }
        $ki = $ev.Key
        if ($ki.Key -eq [ConsoleKey]::Escape -or $ki.Key -eq [ConsoleKey]::Enter -or $ki.Key -eq [ConsoleKey]::F1 -or $ki.Key -eq [ConsoleKey]::Q -or $ki.KeyChar -eq '?') { break }
        if ($ki.Key -eq [ConsoleKey]::UpArrow) { if ($top -gt 0) { $top--; & $draw } }
        elseif ($ki.Key -eq [ConsoleKey]::DownArrow) { if ($top + $view -lt $total) { $top++; & $draw } }
        elseif ($ki.Key -eq [ConsoleKey]::PageUp) { $top = [Math]::Max(0, $top - $view); & $draw }
        elseif ($ki.Key -eq [ConsoleKey]::PageDown) { $top = [Math]::Min([Math]::Max(0, $total - $view), $top + $view); & $draw }
    }
    try { [Console]::Clear() } catch { }
    $script:RedrawRequested = $true
    $script:LyricsNeedClear = $true
}

function Invoke-VkTokenPrompt {
    if (-not $script:Interactive) { return }
    $script:InputBuffer = ''
    $tok = $null
    if (-not $script:UseUi) {
        $line = Read-ConsolePrompt 'Токен VK (Enter - отмена; инструкция - VK-README.txt):'
        if ($null -eq $line) { return }
        $line = [string]$line
        if (-not $line.Trim()) { return }
        $tok = Set-VkToken $line
        if (-not $tok) {
            Set-Message 'Токен не распознан. Вставьте значение access_token или ссылку, где оно есть.' -IsError
            return
        }
    } else {
        $title = 'VK Музыка - аккаунт'
        $hotkeys = 'Enter: открыть браузер . Tab: вставить токен . Esc: отмена'
        $status = 'Нажми Enter — откроется браузер VK для входа и получения токена.'
        $statusColor = 'Yellow'
        $lines = @(
            '1. Нажми Enter или открой в браузере ссылку VK:',
            ('   ' + [string]$script:VkAuthUrl),
            '2. Разреши доступ приложению (права: audio, offline).',
            '3. Тебя перебросит на пустую страницу oauth.vk.com/blank.html.',
            '4. Скопируй из адресной строки значение access_token=... (до знака &).',
            '5. Нажми Tab и вставь токен.'
        )
        Show-AuthPanel -Title $title -Lines $lines -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
        $done = $false
        while (-not $done) {
            $ev = $null
            try { $ev = Get-ConsoleInputEvent } catch { $ev = $null }
            if ($null -eq $ev) { Start-Sleep -Milliseconds 35; continue }
            if ($ev.Kind -ne 'key') { continue }
            $ki = $ev.Key
            if ($ki.Key -eq [ConsoleKey]::Escape) { break }
            if ($ki.Key -eq [ConsoleKey]::Enter) {
                if (Open-UrlInBrowser ([string]$script:VkAuthUrl)) {
                    $status = 'Браузер открыт. После входа скопируй access_token из адресной строки и нажми Tab.'
                    $statusColor = 'Yellow'
                } else {
                    $status = 'Не удалось открыть браузер. Скопируй ссылку выше и открой её вручную.'
                    $statusColor = 'Red'
                }
                Show-AuthPanel -Title $title -Lines $lines -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
                continue
            }
            if ($ki.Key -eq [ConsoleKey]::Tab) {
                $line = Read-ConsolePrompt 'Токен VK (Enter - отмена):'
                if ($null -ne $line -and ([string]$line).Trim()) {
                    $t = Set-VkToken ([string]$line)
                    if ($t) { $tok = $t; $done = $true; break }
                    $status = 'Токен не распознан. Вставьте значение access_token или ссылку, где оно есть (Tab).'
                    $statusColor = 'Red'
                }
                Show-AuthPanel -Title $title -Lines $lines -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
                continue
            }
        }
        $script:RedrawRequested = $true
        try { [Console]::CursorVisible = $false } catch { }
        if (-not $done -or -not $tok) { return }
    }
    if ($script:VkSaveError) {
        Set-Message ("Токен принят, но не сохранён в vk-token.txt: " + $script:VkSaveError) -DurationSeconds 8 -IsError
    }
    if ($script:Tab -ne 'vk') { Switch-Tab 'vk' } else { Invoke-VkLoad }
}

function Initialize-Icy {
    $script:IcyAvailable = $false
    try {
        $cur = [Net.ServicePointManager]::SecurityProtocol
        if (($cur -band [Net.SecurityProtocolType]::Tls12) -eq 0) {
            [Net.ServicePointManager]::SecurityProtocol = $cur -bor [Net.SecurityProtocolType]::Tls12
        }
        if (-not ('PsRadio.IcyReader' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;

namespace PsRadio {
    public sealed class IcyReader : IDisposable {
        private readonly object gate = new object();
        private CancellationTokenSource cts;
        private volatile string title = "";
        private volatile string error = "";
        private volatile string stationName = "";
        private volatile bool active;
        private int generation;

        public string Title { get { return title; } }
        public string Error { get { return error; } }
        public string StationName { get { return stationName; } }
        public bool Active { get { return active; } }

        public IcyReader(string url) { Start(url); }

        public void Start(string url) {
            Stop();
            CancellationTokenSource local = new CancellationTokenSource();
            int gen;
            lock (gate) { cts = local; gen = ++generation; }
            title = ""; error = ""; stationName = ""; active = true;
            Task.Run(() => Run(url, local, gen));
        }

        public void Stop() {
            CancellationTokenSource old;
            lock (gate) { old = cts; cts = null; generation++; }
            active = false;
            if (old != null) { try { old.Cancel(); } catch { } }
        }

        public void Dispose() { Stop(); }

        private bool Current(int gen, CancellationTokenSource local) {
            lock (gate) { return gen == generation && cts == local; }
        }

        private async Task Run(string url, CancellationTokenSource local, int gen) {
            CancellationToken ct = local.Token;
            try {
                HttpWebRequest req = (HttpWebRequest)WebRequest.Create(url);
                req.Method = "GET";
                req.UserAgent = "PowerShell-Radio/1.0";
                req.Headers.Add("Icy-MetaData", "1");
                req.Accept = "*/*";
                req.AllowAutoRedirect = true;
                req.Timeout = 15000;
                req.AutomaticDecompression = DecompressionMethods.None;
                req.KeepAlive = false;
                using (ct.Register(() => { try { req.Abort(); } catch { } })) {
                    using (WebResponse resp = await req.GetResponseAsync().ConfigureAwait(false)) {
                        string metaintHeader = resp.Headers["icy-metaint"];
                        int metaint;
                        if (!int.TryParse(metaintHeader, out metaint) || metaint <= 0 || metaint > 1048576) { active = false; return; }
                        if (Current(gen, local)) stationName = resp.Headers["icy-name"] ?? "";
                        using (Stream s = resp.GetResponseStream())
                        using (ct.Register(() => { try { s.Dispose(); } catch { } })) {
                            byte[] audio = new byte[metaint];
                            byte[] meta = new byte[16 * 255];
                            while (!ct.IsCancellationRequested) {
                                int need = metaint;
                                while (need > 0) {
                                    int n = await s.ReadAsync(audio, 0, need, ct).ConfigureAwait(false);
                                    if (n <= 0) return;
                                    need -= n;
                                }
                                int len = s.ReadByte();
                                if (len <= 0) return;
                                int metaLen = len * 16;
                                if (metaLen == 0) continue;
                                int got = 0;
                                while (got < metaLen) {
                                    int n = await s.ReadAsync(meta, got, metaLen - got, ct).ConfigureAwait(false);
                                    if (n <= 0) return;
                                    got += n;
                                }
                                if (!Current(gen, local)) return;
                                string t = ParseTitle(Decode(meta, metaLen));
                                if (t != null) title = t;
                            }
                        }
                    }
                }
            } catch (Exception ex) {
                if (Current(gen, local) && !ct.IsCancellationRequested) { error = ex.Message; }
            } finally {
                if (Current(gen, local)) active = false;
            }
        }

        private static string Decode(byte[] meta, int len) {
            try { return new UTF8Encoding(false, true).GetString(meta, 0, len); }
            catch {
                try { return Encoding.GetEncoding(1251).GetString(meta, 0, len); }
                catch { return Encoding.Default.GetString(meta, 0, len); }
            }
        }

        public static string ParseTitle(string raw) {
            if (raw == null) return null;
            raw = raw.Trim('\0', ' ', '\r', '\n', '\t');
            const string key = "StreamTitle='";
            int i = raw.IndexOf(key, StringComparison.Ordinal);
            if (i < 0) return null;
            i += key.Length;
            int j = raw.IndexOf("';", i, StringComparison.Ordinal);
            string t = (j < 0) ? raw.Substring(i) : raw.Substring(i, j - i);
            t = t.Replace("\\'", "'");
            t = Regex.Replace(t, "\\s+", " ").Trim();
            if (t.Length == 0) return null;
            return t;
        }
    }
}
'@
        }
        $script:IcyAvailable = $true
    } catch {
        $script:IcyAvailable = $false
    }
}

function Start-Icy {
    param([string]$StreamUrl)
    Stop-Icy
    if (-not $script:IcyAvailable) { return }
    try { $script:Icy = New-Object PsRadio.IcyReader($StreamUrl) } catch { $script:Icy = $null }
}

function Stop-Icy {
    if ($script:Icy) {
        try { $script:Icy.Dispose() } catch { }
        $script:Icy = $null
    }
    $script:IcyTitle = ''
}

function Initialize-Player {
    Add-Type -AssemblyName System.Windows.Forms
    try {
        $script:Wmp = New-Object -ComObject WMPlayer.OCX -ErrorAction Stop
    } catch {
        throw ("Не удалось запустить Windows Media Player (WMPlayer.OCX). " +
               "Включите компонент Windows Media Player в разделе 'Дополнительные компоненты' и повторите попытку. " +
               "Подробности: " + $_.Exception.Message)
    }
    try { $script:Wmp.settings.enableErrorDialogs = $false } catch { }
    $script:Wmp.settings.volume = [int]$script:Volume
    $script:Wmp.settings.mute = $false
}

function Format-Time {
    param([double]$TotalSeconds)
    if ($TotalSeconds -lt 0) { $TotalSeconds = 0 }
    $ts = [TimeSpan]::FromSeconds([Math]::Floor($TotalSeconds))
    if ($ts.TotalHours -ge 1) { return ('{0:00}:{1:00}:{2:00}' -f [int]$ts.TotalHours, $ts.Minutes, $ts.Seconds) }
    return ('{0:00}:{1:00}' -f $ts.Minutes, $ts.Seconds)
}

function Set-Message {
    param([string]$Text, [int]$DurationSeconds = 4, [switch]$IsError)
    $script:Message = $Text
    $script:MessageIsError = [bool]$IsError
    $script:MessageUntil = (Get-Date).AddSeconds($DurationSeconds)
}

function Get-WmpPlayState {
    try { return [int]$script:Wmp.playState } catch { return -1 }
}

function Start-Playback {
    param([int]$Index)
    if ($Index -lt 0 -or $Index -ge $script:Stations.Count) { return }
    $now = Get-Date
    $st = $script:Stations[$Index]
    if ($script:WaveActive) { Stop-VkWaveState }
    $script:CurrentSource = 'radio'
    $script:CurrentIndex = $Index
    $script:RadioCursor = $Index
    if ($script:Tab -eq 'radio') { $script:CursorIndex = $Index }
    $script:InputBuffer = ''
    $script:ReconnectAttempts = 0
    $script:ReconnectAt = $null
    $script:FailedReason = ''
    $script:State = 'starting'
    $script:StateSince = $now
    $script:LastPos = -1.0
    $script:LastPosChange = $now
    $script:PlayStartedAt = $now
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    Start-Icy $st.Url
    try {
        $script:Wmp.URL = $st.Url
        $script:Wmp.controls.play()
    } catch {
        Handle-PlaybackFailure 'ошибка запуска потока'
    }
}

function Start-MusicPlayback {
    param([int]$Index)
    if ($script:Music.Count -eq 0) { return }
    if ($Index -lt 0 -or $Index -ge $script:Music.Count) { return }
    if (-not (Test-Path -LiteralPath $script:Music[$Index].Path)) {
        [void](Update-MusicLibrary -Force)
        if ($script:Music.Count -eq 0) {
            Set-Message 'Плейлист пуст. Положите музыку в папку Music (O - открыть) и нажмите F5.' -DurationSeconds 4
            return
        }
        if ($Index -ge $script:Music.Count) { $Index = $script:Music.Count - 1 }
        if (-not (Test-Path -LiteralPath $script:Music[$Index].Path)) {
            Set-Message "Файл не найден: $($script:Music[$Index].Name)" -IsError
            Handle-MusicFailure 'файл не найден'
            return
        }
    }
    $now = Get-Date
    $track = $script:Music[$Index]
    if ($script:WaveActive) { Stop-VkWaveState }
    $script:CurrentSource = 'music'
    $script:CurrentIndex = $Index
    $script:MusicCursor = $Index
    if ($script:Tab -eq 'music') { $script:CursorIndex = $Index }
    $script:InputBuffer = ''
    $script:ReconnectAttempts = 0
    $script:ReconnectAt = $null
    $script:FailedReason = ''
    $script:State = 'starting'
    $script:StateSince = $now
    $script:LastPos = -1.0
    $script:LastPosChange = $now
    $script:PlayStartedAt = $now
    $script:MusicTagLabel = ''
    $script:MusicTagLoaded = $false
    $script:TrackDuration = 0.0
    if ($script:LyricsMode) { $script:LyricsNeedClear = $true }
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    try {
        $script:Wmp.URL = $track.Path
        $script:Wmp.controls.play()
    } catch {
        Handle-MusicFailure 'ошибка открытия файла'
    }
}

function Handle-MusicFailure {
    param([string]$Reason)
    $now = Get-Date
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    $script:State = 'failed'
    $script:StateSince = $now
    $script:FailedReason = $Reason
    $script:ReconnectAttempts = 0
    $script:ReconnectAt = $null
    $script:TrackDuration = 0.0
}

function Advance-MusicTrack {
    if ($script:Music.Count -eq 0) {
        Handle-MusicFailure 'плейлист пуст'
        return
    }
    $mode = [string]$script:RepeatMode
    if ($mode -eq 'one' -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Music.Count) {
        Start-MusicPlayback $script:CurrentIndex
        return
    }
    if ([bool]$script:ShuffleMode -and $script:Music.Count -gt 1) {
        $next = Get-ShuffleNextIndex -Tag 'music' -Count $script:Music.Count -Current $script:CurrentIndex -Auto
        if ($next -lt 0) { Complete-ListEnd; return }
        Start-MusicPlayback $next
        return
    }
    $next = $script:CurrentIndex + 1
    if ($next -ge $script:Music.Count) {
        if ($mode -eq 'off') { Complete-ListEnd; return }
        $next = 0
    }
    if ($next -lt 0) { $next = 0 }
    Start-MusicPlayback $next
}

function Update-MusicMeta {
    if ($script:MusicTagLoaded) { return }
    $track = $null
    if ($script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Music.Count) { $track = $script:Music[$script:CurrentIndex] }
    try {
        $cm = $script:Wmp.currentMedia
        if ($null -eq $cm) { return }
        try {
            $dur = [double]$cm.duration
            if ($dur -gt 0) { $script:TrackDuration = $dur }
        } catch { }
        $title = ''
        $artist = ''
        try { $title = [string]$cm.getItemInfo('Title') } catch { }
        try { $artist = [string]$cm.getItemInfo('Artist') } catch { }
        $title = ([string]$title -replace '[\x00-\x1F]', ' ' -replace '\s+', ' ').Trim()
        $artist = ([string]$artist -replace '[\x00-\x1F]', ' ' -replace '\s+', ' ').Trim()
        $label = ''
        if ($artist -and $title) { $label = "$artist - $title" }
        elseif ($title) { $label = $title }
        elseif ($artist) { $label = $artist }
        elseif ($track) { $label = $track.Name }
        if ($label) { $script:MusicTagLabel = $label }
        $script:MusicTagLoaded = $true
    } catch { }
}

function Update-MusicPlayer {
    $now = Get-Date
    $ps = Get-WmpPlayState
    $state = $script:State
    if ($state -eq 'playing') {
        if ($ps -eq 3) {
            Update-MusicMeta
        }
        elseif ($ps -eq 2) {
            if (($now - $script:StateSince).TotalSeconds -gt 1.0) { $script:State = 'paused'; $script:StateSince = $now }
        }
        elseif ($ps -eq 1 -or $ps -eq 8) {
            Advance-MusicTrack
        }
        elseif ($ps -eq 6 -or $ps -eq 7 -or $ps -eq 9) {
            $script:State = 'buffering'
            $script:StateSince = $now
            $script:LastPos = -1.0
        }
        else {
            Handle-MusicFailure 'файл не воспроизводится'
        }
    }
    elseif ($state -eq 'starting' -or $state -eq 'buffering') {
        if ($ps -eq 3) {
            $script:State = 'playing'; $script:StateSince = $now; $script:PlayStartedAt = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
            Update-MusicMeta
        }
        elseif ($ps -eq 2) { $script:State = 'paused'; $script:StateSince = $now }
        elseif ($ps -eq 8) {
            Advance-MusicTrack
        }
        elseif ($ps -eq 9 -or $ps -eq 7 -or $ps -eq 6) {
            if (($now - $script:StateSince).TotalSeconds -gt $script:ConnectTimeout) { Handle-MusicFailure 'истекло время ожидания' }
        }
        elseif (($now - $script:StateSince).TotalSeconds -ge 1.2) {
            Handle-MusicFailure 'файл не воспроизводится или повреждён'
        }
    }
    elseif ($state -eq 'paused') {
        if ($ps -eq 3) {
            $script:State = 'playing'; $script:StateSince = $now; $script:PlayStartedAt = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
        }
        elseif ($ps -eq 1 -or $ps -eq 8) {
            Advance-MusicTrack
        }
    }
}

function Handle-PlaybackFailure {
    param([string]$Reason)
    if ($script:State -eq 'idle' -or $script:State -eq 'stopped' -or $script:State -eq 'failed' -or $script:State -eq 'reconnecting') { return }
    $now = Get-Date
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    if ($script:NoReconnect -or $script:ReconnectAttempts -ge $script:MaxReconnect) {
        $script:State = 'failed'
        $script:StateSince = $now
        $script:FailedReason = $Reason
        return
    }
    $script:ReconnectAttempts++
    $script:ReconnectAt = $now.AddSeconds($script:ReconnectDelaySeconds)
    $script:State = 'reconnecting'
    $script:StateSince = $now
    $script:FailedReason = $Reason
}

function Update-Player {
    if ($script:CurrentSource -eq 'music') { Update-MusicPlayer; return }
    if ($script:CurrentSource -eq 'vk') { Update-VkPlayer; return }
    if ($script:CurrentSource -eq 'yandex') { Update-YandexPlayer; return }
    $now = Get-Date
    if ($script:Icy) {
        try {
            $t = $script:Icy.Title
            if ($t -and $t -ne $script:IcyTitle) { $script:IcyTitle = $t }
        } catch { }
    }
    $state = $script:State
    if ($state -eq 'playing') {
        $ps = Get-WmpPlayState
        if ($ps -eq 3) {
            $pos = -1.0
            try { $pos = [double]$script:Wmp.controls.currentPosition } catch { }
            if ($pos -gt $script:LastPos + 0.05) {
                $script:LastPos = $pos
                $script:LastPosChange = $now
            } elseif (($now - $script:LastPosChange).TotalSeconds -gt $script:StallTimeout) {
                Handle-PlaybackFailure 'поток завис (нет данных)'
                return
            }
            if ($script:ReconnectAttempts -gt 0 -and ($now - $script:PlayStartedAt).TotalSeconds -gt 5) { $script:ReconnectAttempts = 0 }
        }
        elseif ($ps -eq 2) {
            if (($now - $script:StateSince).TotalSeconds -gt 1.0) { $script:State = 'paused'; $script:StateSince = $now }
        }
        elseif ($ps -eq 6 -or $ps -eq 7 -or $ps -eq 9) {
            $script:State = 'buffering'
            $script:StateSince = $now
            $script:LastPos = -1.0
        }
        else {
            Handle-PlaybackFailure 'поток завершён или недоступен'
        }
    }
    elseif ($state -eq 'starting') {
        $ps = Get-WmpPlayState
        if ($ps -eq 3) {
            $script:State = 'playing'; $script:StateSince = $now; $script:PlayStartedAt = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
        }
        elseif ($ps -eq 2) { $script:State = 'paused'; $script:StateSince = $now }
        elseif ($ps -eq 6 -or $ps -eq 7 -or $ps -eq 9) {
            if (($now - $script:StateSince).TotalSeconds -gt $script:ConnectTimeout) { Handle-PlaybackFailure 'истекло время ожидания потока' }
        }
        elseif (($now - $script:StateSince).TotalSeconds -ge 1.0) {
            Handle-PlaybackFailure 'поток недоступен или не содержит аудио'
        }
    }
    elseif ($state -eq 'buffering') {
        $ps = Get-WmpPlayState
        if ($ps -eq 3) {
            $script:State = 'playing'; $script:StateSince = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
        }
        elseif ($ps -eq 2) { $script:State = 'paused'; $script:StateSince = $now }
        elseif ($ps -eq 6 -or $ps -eq 7 -or $ps -eq 9) {
            if (($now - $script:StateSince).TotalSeconds -gt $script:ConnectTimeout) { Handle-PlaybackFailure 'поток перестал отвечать' }
        }
        elseif (($now - $script:StateSince).TotalSeconds -ge 1.0) {
            Handle-PlaybackFailure 'поток завершён или недоступен'
        }
    }
    elseif ($state -eq 'paused') {
        $ps = Get-WmpPlayState
        if ($ps -eq 3) {
            $script:State = 'playing'; $script:StateSince = $now; $script:PlayStartedAt = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
        }
    }
    elseif ($state -eq 'reconnecting') {
        if ($now -ge $script:ReconnectAt) {
            $st = $script:Stations[$script:CurrentIndex]
            $script:State = 'starting'; $script:StateSince = $now; $script:PlayStartedAt = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
            Stop-Icy
            Start-Icy $st.Url
            try {
                $script:Wmp.URL = $st.Url
                $script:Wmp.controls.play()
            } catch {
                Handle-PlaybackFailure 'ошибка запуска потока'
            }
        }
    }
}

function Invoke-VolumeChange {
    param([int]$Delta)
    $script:Volume = [Math]::Max(0, [Math]::Min(100, $script:Volume + $Delta))
    if ($script:Muted) {
        $script:Muted = $false
        try { $script:Wmp.settings.mute = $false } catch { }
    }
    try { $script:Wmp.settings.volume = [int]$script:Volume } catch { }
    $script:RedrawRequested = $true
}

function Invoke-MouseWheel {
    # Колесо мыши: один щелчок = один шаг. Без Alt - прокрутка списка (ровно один трек за щелчок);
    # с зажатым Alt - громкость (+/-5% за щелчок). Стрелки и +/- меняют громкость по 1%.
    param([int]$Delta, [bool]$Alt = $false)
    if ($Delta -eq 0) { return }
    $dir = 1
    if ($Delta -lt 0) { $dir = -1 }
    if ($Alt) { Invoke-VolumeChange (5 * $dir); return }
    # Прокрутка списка: колесо вниз (Delta<0) - к следующему треку, колесо вверх - к предыдущему.
    $listDir = -$dir
    if ($script:PlaylistsOpen) {
        try { Move-PlaylistsCursor $listDir } catch { }
        return
    }
    if ($script:LyricsMode) { return }
    $count = 0
    try { $count = [int](Get-ActiveCount) } catch { $count = 0 }
    if ($count -le 0) { return }
    $cur = [int]$script:CursorIndex
    if ($cur -lt 0) { $cur = 0 }
    if ($cur -ge $count) { $cur = $count - 1 }
    $new = $cur + $listDir
    if ($new -lt 0) { $new = 0 }
    if ($new -ge $count) { $new = $count - 1 }
    if ($new -ne $script:CursorIndex) {
        Set-Cursor $new
        $script:RedrawRequested = $true
    }
}

function Invoke-MuteToggle {
    $script:Muted = -not $script:Muted
    try { $script:Wmp.settings.mute = [bool]$script:Muted } catch { }
    $script:RedrawRequested = $true
}

function Start-ActivePlayback {
    if ($script:Tab -eq 'vk') {
        if (-not $script:VkToken) {
            Set-Message 'Вход в VK не выполнен. Нажмите K и вставьте токен (подсказка на экране).' -DurationSeconds 4
            return
        }
        if ($script:WaveActive -and $script:CurrentSource -eq 'vk') {
            if ($script:WaveTrack) {
                $script:WaveFailStreak = 0
                $script:WaveSkipAt = $null
                Start-VkWaveTrack $script:WaveTrack
            } else {
                Start-VkWave
            }
            return
        }
        if ($script:Vk.Count -eq 0) {
            Invoke-VkLoad
            if ($script:Vk.Count -eq 0) {
                if ($script:VkError) { Set-Message ("VK Музыка: " + $script:VkError) -DurationSeconds 6 -IsError }
                elseif ($script:VkLoaded) { Set-Message 'В списке VK нет треков. Нажмите F5, чтобы обновить.' -DurationSeconds 4 }
                return
            }
        }
        $idx = $script:CursorIndex
        if ($script:State -ne 'idle' -and $script:CurrentSource -eq 'vk' -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Vk.Count) { $idx = $script:CurrentIndex }
        if ($idx -lt 0 -or $idx -ge $script:Vk.Count) { $idx = 0 }
        Start-VkPlayback $idx
    } elseif ($script:Tab -eq 'yandex') {
        if ($script:YandexWaveActive -and $script:CurrentSource -eq 'yandex') {
            if ($script:YandexWaveTrack) {
                $script:YandexWaveFailStreak = 0
                $script:YandexWaveSkipAt = $null
                Start-YandexWaveTrack $script:YandexWaveTrack
            } else { Start-YandexWave }
            return
        }
        if ($null -eq $script:Yandex -or $script:Yandex.Count -eq 0) {
            if ($script:YandexError) { Set-Message $script:YandexError -DurationSeconds 6 -IsError }
            elseif (-not $script:YandexQuery) { Set-Message 'Яндекс Музыка: нажмите F для поиска или W - Моя волна.' -DurationSeconds 4 }
            else { Set-Message 'В Яндекс Музыке ничего не найдено. Нажмите F и измените запрос.' -DurationSeconds 4 }
            return
        }
        $idx = $script:CursorIndex
        if ($script:State -ne 'idle' -and $script:CurrentSource -eq 'yandex' -and -not $script:YandexWaveActive -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Yandex.Count) { $idx = $script:CurrentIndex }
        if ($idx -lt 0 -or $idx -ge $script:Yandex.Count) { $idx = 0 }
        Start-YandexPlayback $idx
    } elseif ($script:Tab -eq 'music') {
        if ($script:Music.Count -eq 0) {
            Set-Message 'Плейлист пуст. Положите музыку в папку Music (O - открыть) и нажмите F5.' -DurationSeconds 4
            return
        }
        $idx = $script:CursorIndex
        if ($script:State -ne 'idle' -and $script:CurrentSource -eq 'music' -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Music.Count) { $idx = $script:CurrentIndex }
        if ($idx -lt 0 -or $idx -ge $script:Music.Count) { $idx = 0 }
        Start-MusicPlayback $idx
    } else {
        $idx = $script:CursorIndex
        if ($script:State -ne 'idle' -and $script:CurrentSource -eq 'radio' -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Stations.Count) { $idx = $script:CurrentIndex }
        if ($idx -lt 0 -or $idx -ge $script:Stations.Count) { $idx = 0 }
        Start-Playback $idx
    }
}

function Invoke-MusicRefresh {
    $script:LyricsCache = @{}
    [void](Update-MusicLibrary -Force)
}

function Invoke-PauseToggle {
    $now = Get-Date
    switch ($script:State) {
        'playing' {
            try { $script:Wmp.controls.pause() } catch { }
            $script:State = 'paused'
            $script:StateSince = $now
        }
        'paused' {
            $script:State = 'playing'
            $script:StateSince = $now
            $script:LastPos = -1.0
            $script:LastPosChange = $now
            try { $script:Wmp.controls.play() } catch {
                if ($script:CurrentSource -eq 'music') { Start-MusicPlayback $script:CurrentIndex }
                elseif ($script:CurrentSource -eq 'vk') {
                    if ($script:WaveActive -and $script:WaveTrack) { Start-VkWaveTrack $script:WaveTrack } else { Start-VkPlayback $script:CurrentIndex }
                }
                elseif ($script:CurrentSource -eq 'yandex') { if ($script:YandexWaveActive -and $script:YandexWaveTrack) { Start-YandexWaveTrack $script:YandexWaveTrack } else { Start-YandexPlayback $script:CurrentIndex } }
                else { Start-Playback $script:CurrentIndex }
            }
        }
        'idle' { Start-ActivePlayback }
        'stopped' { Start-ActivePlayback }
        'failed' { Start-ActivePlayback }
    }
}

function Invoke-Stop {
    if ($script:State -eq 'idle' -or $script:State -eq 'stopped' -or $script:State -eq 'failed') { return }
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    $script:State = 'stopped'
    $script:StateSince = Get-Date
    $script:ReconnectAt = $null
    $script:WaveSkipAt = $null
    $script:WaveFailStreak = 0
    $script:YandexWaveHold = $false
    $script:YandexWaveRetryAt = $null
    $script:YandexWaveSkipAt = $null
    Set-Message 'Воспроизведение остановлено.' -DurationSeconds 3
}

function Invoke-Reconnect {
    $retry = (Test-PlaybackActive) -or ($script:State -eq 'failed')
    # Ничего не играет и открыта вкладка VK: R обновляет список VK.
    if (-not $retry -and -not $script:WaveActive -and $script:Tab -eq 'vk' -and $script:VkToken) {
        Invoke-VkLoad
        return
    }
    # Ничего не играет и открыта вкладка Яндекс Музыка: R повторяет последний поиск.
    if (-not $retry -and $script:Tab -eq 'yandex' -and $script:YandexQuery) {
        Invoke-YandexSearch -Query $script:YandexQuery
        return
    }
    switch ($script:CurrentSource) {
        'vk' {
            if ($script:WaveActive) {
                if ($script:State -eq 'failed' -or $script:WaveFailStreak -gt 0) {
                    # После ошибки - пробуем следующий трек волны.
                    $script:WaveFailStreak = 0
                    $script:WaveSkipAt = $null
                    if (-not (Next-VkWaveTrack)) {
                        $script:WaveActive = $false
                        Handle-VkFailure 'нет треков для волны'
                        Set-Message 'Волна: не удалось подобрать следующий трек.' -DurationSeconds 6 -IsError
                    }
                } elseif ($script:WaveTrack) {
                    $script:WaveFailStreak = 0
                    $script:WaveSkipAt = $null
                    Start-VkWaveTrack $script:WaveTrack
                } else {
                    Start-VkWave
                }
                return
            }
            if ($script:Vk.Count -gt 0) {
                if ($script:VkToken) { Invoke-VkLoad }
                if ($script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Vk.Count) { Start-VkPlayback $script:CurrentIndex }
            } elseif ($script:VkToken) {
                Invoke-VkLoad
            }
        }
        'music' {
            if ($script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Music.Count) { Start-MusicPlayback $script:CurrentIndex }
            elseif ($script:Tab -eq 'vk' -and $script:VkToken) { Invoke-VkLoad }
        }
        'yandex' {
            if ($script:YandexWaveActive) {
                if ($script:YandexWaveHold -or $script:State -eq 'failed' -or $script:YandexWaveFailStreak -gt 0) {
                    $script:YandexWaveFailStreak = 0
                    $script:YandexWaveSkipAt = $null
                    $script:YandexWaveErr = ''
                    $script:YandexWaveRetryAt = $null
                    $script:YandexWaveHold = $false
                    $t = $null
                    try { $t = Get-NextYandexWaveTrack } catch { $script:YandexWaveErr = $_.Exception.Message }
                    if ($null -ne $t) {
                        $script:YandexWaveRetryCount = 0
                        Start-YandexWaveTrack $t
                    } else {
                        $why = 'нет треков'
                        if ($script:YandexWaveErr) { $why = $script:YandexWaveErr }
                        Enter-YandexWaveHold $why
                    }
                } elseif ($script:YandexWaveTrack) {
                    $script:YandexWaveFailStreak = 0
                    $script:YandexWaveSkipAt = $null
                    Start-YandexWaveTrack $script:YandexWaveTrack
                } else { Start-YandexWave }
                return
            }
            if ($null -ne $script:Yandex -and $script:Yandex.Count -gt 0) {
                $idx = $script:CurrentIndex
                if ($idx -lt 0 -or $idx -ge $script:Yandex.Count) { $idx = 0 }
                Start-YandexPlayback $idx
            }
        }
        default {
            if ($script:Tab -eq 'vk' -and $script:VkToken) { Invoke-VkLoad }
        }
    }
}

function Invoke-StepStation {
    param([int]$Dir)
    $tab = $script:Tab
    if ($tab -eq 'vk' -and $script:WaveActive -and $script:CurrentSource -eq 'vk' -and (Test-PlaybackActive)) {
        # В режиме «Моей волны»: вправо - следующий трек волны, влево - заново текущий.
        if ($Dir -gt 0) {
            if (-not (Next-VkWaveTrack)) {
                $script:WaveActive = $false
                Handle-VkFailure 'нет треков для волны'
                Set-Message 'Волна: не удалось подобрать следующий трек.' -DurationSeconds 6 -IsError
            }
        } elseif ($script:WaveTrack) {
            $script:WaveFailStreak = 0
            $script:WaveSkipAt = $null
            Start-VkWaveTrack $script:WaveTrack
        }
        return
    }
    if ($tab -eq 'yandex' -and $script:YandexWaveActive -and $script:CurrentSource -eq 'yandex' -and (Test-PlaybackActive)) {
        # В режиме «Моей волны»: вправо - следующий трек волны, влево - заново текущий.
        if ($Dir -gt 0) {
            if ($script:YandexWaveTrack) {
                $sid = ''
                try { if ($null -ne $script:YandexWaveTrack.PSObject.Properties['Id']) { $sid = [string]$script:YandexWaveTrack.Id } } catch { $sid = '' }
                try { [void](Send-YandexWaveFeedback -Type 'skip' -TrackId $sid) } catch { }
            }
            if (-not (Next-YandexWaveTrack)) {
                $why = 'нет треков'
                if ($script:YandexWaveErr) { $why = $script:YandexWaveErr }
                Enter-YandexWaveHold $why
            }
        } elseif ($script:YandexWaveTrack) {
            $script:YandexWaveFailStreak = 0
            $script:YandexWaveSkipAt = $null
            Start-YandexWaveTrack $script:YandexWaveTrack
        }
        return
    }
    $count = Get-ActiveCount
    if ($count -le 0) {
        if ($tab -eq 'music') { Set-Message 'Плейлист пуст. Положите музыку в папку Music (O - открыть) и нажмите F5.' -DurationSeconds 3 }
        elseif ($tab -eq 'vk') {
            if (-not $script:VkToken) { Set-Message 'Вход в VK не выполнен. Нажмите K и вставьте токен.' -DurationSeconds 3 }
            elseif ($script:VkLoaded -and -not $script:VkError) { Set-Message 'В списке VK нет треков. Нажмите F5, чтобы обновить.' -DurationSeconds 3 }
        }
        elseif ($tab -eq 'yandex') {
            if ($script:YandexError) { Set-Message $script:YandexError -DurationSeconds 4 -IsError }
            elseif (-not $script:YandexQuery) { Set-Message 'Яндекс Музыка: нажмите F для поиска или W - Моя волна.' -DurationSeconds 3 }
            elseif ($script:YandexSearched) { Set-Message 'В Яндекс Музыке ничего не найдено. Нажмите F и измените запрос.' -DurationSeconds 3 }
        }
        return
    }
    if (-not (Test-PlaybackActive)) {
        $base = $script:CursorIndex
        if ($base -lt 0 -or $base -ge $count) { $base = 0 }
        Set-Cursor ((($base + $Dir) % $count + $count) % $count)
        $script:RedrawRequested = $true
        return
    }
    $base = $script:CursorIndex
    if ($script:CurrentSource -eq $tab -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $count) { $base = $script:CurrentIndex }
    if ([bool]$script:ShuffleMode -and $count -gt 1) {
        if ($Dir -gt 0) { $next = Get-ShuffleNextIndex -Tag $tab -Count $count -Current $base }
        else { $next = Get-ShufflePrevIndex -Tag $tab -Count $count -Current $base }
    } else {
        $next = (($base + $Dir) % $count + $count) % $count
    }
    if ($tab -eq 'music') { Start-MusicPlayback $next }
    elseif ($tab -eq 'vk') { Start-VkPlayback $next }
    elseif ($tab -eq 'yandex') { Start-YandexPlayback $next }
}

function Apply-InputBuffer {
    $text = $script:InputBuffer
    $script:InputBuffer = ''
    $script:RedrawRequested = $true
    if (-not $text) { return }
    $n = 0
    if (-not [int]::TryParse($text, [ref]$n)) { return }
    if ($script:Tab -eq 'vk') {
        if (-not $script:VkToken) {
            Set-Message 'Вход в VK не выполнен. Нажмите K и вставьте токен.' -DurationSeconds 4
            return
        }
        if ($script:Vk.Count -eq 0) {
            Invoke-VkLoad
            if ($script:Vk.Count -eq 0) {
                if ($script:VkError) { Set-Message ("VK Музыка: " + $script:VkError) -DurationSeconds 6 -IsError }
                elseif ($script:VkLoaded) { Set-Message 'В списке VK нет треков. Нажмите F5, чтобы обновить.' -DurationSeconds 4 }
                return
            }
        }
        if ($n -ge 1 -and $n -le $script:Vk.Count) {
            Start-VkPlayback ($n - 1)
        } else {
            Set-Message "Нет трека VK с номером $n (всего треков: $($script:Vk.Count))." -IsError
        }
    } elseif ($script:Tab -eq 'yandex') {
        if ($null -eq $script:Yandex -or $script:Yandex.Count -eq 0) {
            if ($script:YandexError) { Set-Message $script:YandexError -DurationSeconds 6 -IsError }
            elseif (-not $script:YandexQuery) { Set-Message 'Яндекс Музыка: нажмите F для поиска или W - Моя волна.' -DurationSeconds 4 }
            else { Set-Message 'В Яндекс Музыке ничего не найдено. Нажмите F и измените запрос.' -DurationSeconds 4 }
            return
        }
        if ($n -ge 1 -and $n -le $script:Yandex.Count) {
            Start-YandexPlayback ($n - 1)
        } else {
            Set-Message "Нет трека Яндекс Музыки с номером $n (всего треков: $($script:Yandex.Count))." -IsError
        }
    } elseif ($script:Tab -eq 'music') {
        if ($script:Music.Count -eq 0) {
            Set-Message 'Плейлист пуст. Положите музыку в папку Music (O - открыть) и нажмите F5.' -DurationSeconds 4
            return
        }
        if ($n -ge 1 -and $n -le $script:Music.Count) {
            Start-MusicPlayback ($n - 1)
        } else {
            Set-Message "Нет трека с номером $n (всего треков: $($script:Music.Count))." -IsError
        }
    }
}

function Invoke-Key {
    param([System.ConsoleKeyInfo]$Key)
    $now = Get-Date
    $k = $Key.Key
    $ch = $Key.KeyChar

    if ($k -eq [ConsoleKey]::C -and ($Key.Modifiers -band [ConsoleModifiers]::Control)) {
        $script:QuitRequested = $true
        return
    }
    if ($k -eq [ConsoleKey]::F1 -or $ch -eq '?') { Show-KeyHelp; return }

    # Открыто окно плейлистов (VK / Яндекс Музыка) - все клавиши обрабатывает оно.
    if ($script:PlaylistsOpen) { Invoke-PlaylistsKey $Key; return }

    if ($k -eq [ConsoleKey]::Tab) {
        if ($script:Tab -eq 'music') { Switch-Tab 'vk' }
        elseif ($script:Tab -eq 'vk') { Switch-Tab 'yandex' }
        else { Switch-Tab 'music' }
        return
    }

    if ($k -eq [ConsoleKey]::F5) {
        $script:InputBuffer = ''
        if ($script:Tab -eq 'vk') {
            if ($script:VkToken) {
                if ($null -ne $script:VkPlaylistActive) { [void](Load-VkPlaylistTracks -Playlist $script:VkPlaylistActive -KeepFilter) }
                else { Invoke-VkLoad -KeepFilter }
            }
            else { Set-Message 'Вход в VK не выполнен. Нажмите K и вставьте токен.' -DurationSeconds 3 }
        } elseif ($script:Tab -eq 'yandex') {
            if ($null -ne $script:YandexPlaylistActive) { [void](Load-YandexPlaylistTracks -Playlist $script:YandexPlaylistActive) }
            elseif ($script:YandexQuery) { Invoke-YandexSearch -Query $script:YandexQuery }
            elseif ($script:YandexLikesLoaded) {
                $script:YandexLikesLoaded = $false
                $script:YandexLikedList = $null
                Enter-YandexTab
            }
            else { Invoke-YandexSearchPrompt }
        } else {
            Invoke-MusicRefresh
        }
        return
    }

    if ($ch -ge '0' -and $ch -le '9') {
        if ($script:InputBuffer.Length -lt 3) {
            $script:InputBuffer += [string]$ch
            $script:InputDeadline = $now.AddMilliseconds($script:InputTimeoutMs)
            $script:RedrawRequested = $true
        }
        return
    }

    if ($k -eq [ConsoleKey]::Backspace) {
        if ($script:InputBuffer.Length -gt 0) {
            $script:InputBuffer = $script:InputBuffer.Substring(0, $script:InputBuffer.Length - 1)
            $script:InputDeadline = $now.AddMilliseconds($script:InputTimeoutMs)
            $script:RedrawRequested = $true
        }
        return
    }

    if ($k -eq [ConsoleKey]::Enter) {
        if ($script:InputBuffer.Length -gt 0) {
            Apply-InputBuffer
        } elseif ($script:Tab -eq 'music') {
            if ($script:Music.Count -eq 0) {
                Set-Message 'Плейлист пуст. Положите музыку в папку Music (O - открыть) и нажмите F5.' -DurationSeconds 4
            } else {
                $idx = $script:CursorIndex
                if ($idx -lt 0 -or $idx -ge $script:Music.Count) { $idx = 0 }
                Start-MusicPlayback $idx
            }
        } elseif ($script:Tab -eq 'vk') {
            if (-not $script:VkToken) {
                Set-Message 'Вход в VK не выполнен. Нажмите K и вставьте токен.' -DurationSeconds 4
            } elseif ($script:Vk.Count -eq 0) {
                Start-ActivePlayback
            } else {
                $idx = $script:CursorIndex
                if ($idx -lt 0 -or $idx -ge $script:Vk.Count) { $idx = 0 }
                Start-VkPlayback $idx
            }
        } elseif ($script:Tab -eq 'yandex') {
            if ($null -eq $script:Yandex -or $script:Yandex.Count -eq 0) {
                Start-ActivePlayback
            } else {
                $idx = $script:CursorIndex
                if ($idx -lt 0 -or $idx -ge $script:Yandex.Count) { $idx = 0 }
                Start-YandexPlayback $idx
            }
        }
        return
    }

    # Любая другая клавиша отменяет начатый ввод номера и обрабатывается как команда.
    if ($script:InputBuffer.Length -gt 0) {
        $script:InputBuffer = ''
        $script:RedrawRequested = $true
    }

    if ($k -eq [ConsoleKey]::Escape) {
        if ($script:LyricsMode) {
            $script:LyricsMode = $false
            $script:RedrawRequested = $true
            return
        }
        if ($script:State -eq 'playing' -or $script:State -eq 'starting' -or $script:State -eq 'buffering' -or $script:State -eq 'paused' -or $script:State -eq 'reconnecting') {
            Invoke-Stop
        } else {
            $script:QuitRequested = $true
        }
        return
    }
    if ($k -eq [ConsoleKey]::Spacebar) { Invoke-PauseToggle; return }
    if ($k -eq [ConsoleKey]::LeftArrow) { Invoke-StepStation -1; return }
    if ($k -eq [ConsoleKey]::RightArrow) { Invoke-StepStation 1; return }
    if ($k -eq [ConsoleKey]::UpArrow) { Invoke-VolumeChange 1; return }
    if ($k -eq [ConsoleKey]::DownArrow) { Invoke-VolumeChange -1; return }


    if ($ch -eq '+' -or $ch -eq '=') { Invoke-VolumeChange 1; return }
    if ($ch -eq '-' -or $ch -eq '_') { Invoke-VolumeChange -1; return }
    if ($ch -eq '/') {
        if ($script:Tab -eq 'yandex') { Invoke-YandexSearchPrompt }
        elseif ($script:Tab -eq 'vk') { Invoke-VkFilterPrompt }
        return
    }

    if ($ch) {
        $letter = ([string]$ch).ToLowerInvariant()
        if ($script:KeyActions.ContainsKey($letter)) {
            switch ($script:KeyActions[$letter]) {
                'next' { Invoke-StepStation 1 }
                'prev' { Invoke-StepStation -1 }
                'stop' { Invoke-Stop }
                'mute' { Invoke-MuteToggle }
                'reconnect' { Invoke-Reconnect }
                'openfolder' { Open-MusicFolder }
                'vktoken' { if ($script:Tab -eq 'yandex') { Invoke-YandexTokenPrompt } else { Invoke-VkTokenPrompt } }
                'ysearch' {
                    if ($script:Tab -eq 'yandex') { Invoke-YandexSearchPrompt }
                    elseif ($script:Tab -eq 'vk') { Invoke-VkFilterPrompt }
                }
                'wave' { if ($script:Tab -eq 'yandex') { Invoke-StartYandexWave } else { Invoke-StartWave } }
                'coverstyle' { Invoke-CoverStyleToggle }
                'traytoggle' { Invoke-TrayToggle }
                'lyrics' { Invoke-LyricsToggle }
                'repeat' { Invoke-RepeatCycle }
                'shuffle' { Invoke-ShuffleToggle }
                'playlists' { Invoke-OpenPlaylists }
                'quit' { $script:QuitRequested = $true }
            }
        }
    }
}

function Get-NowText {
    if ($script:CurrentSource -eq 'vk') {
        $label = ''
        $at = Get-VkActiveTrack
        if ($at) { $label = $at.Name }
        switch ($script:State) {
            'starting'     { return 'загрузка трека...' }
            'buffering'    { return 'буферизация...' }
            'paused'       { if ($label) { return ($label + '  (пауза)') } else { return '- (пауза)' } }
            'idle'         { return '-' }
            'stopped'      { return '-' }
            'failed'       { return '-' }
        }
        if ($label) { return $label }
        return '-'
    }
    if ($script:CurrentSource -eq 'yandex') {
        $label = ''
        $at = Get-YandexActiveTrack
        if ($at) { $label = $at.Name }
        switch ($script:State) {
            'starting'     { return 'загрузка трека...' }
            'buffering'    { return 'буферизация...' }
            'paused'       { if ($label) { return ($label + '  (пауза)') } else { return '- (пауза)' } }
            'idle'         { return '-' }
            'stopped'      { return '-' }
            'failed'       { return '-' }
        }
        if ($label) { return $label }
        return '-'
    }
    if ($script:CurrentSource -eq 'music') {
        $label = $script:MusicTagLabel
        if (-not $label -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Music.Count) { $label = $script:Music[$script:CurrentIndex].Name }
        switch ($script:State) {
            'starting'     { return 'открытие файла...' }
            'buffering'    { return 'подготовка к воспроизведению...' }
            'paused'       { if ($label) { return ($label + '  (пауза)') } else { return '- (пауза)' } }
            'idle'         { return '-' }
            'stopped'      { return '-' }
            'failed'       { return '-' }
        }
        if ($label) { return $label }
        return '-'
    }
    return '-'
}


function Get-StatusInfo {
    $now = Get-Date
    if ($script:Message -and $now -lt $script:MessageUntil) {
        if ($script:MessageIsError) { return @{ Text = ' ' + $script:Message; Color = 'Red' } }
        return @{ Text = ' ' + $script:Message; Color = 'Yellow' }
    }
    if ($script:YandexPreparing) {
        $pn = ''
        try { $pn = [string]$script:YandexPrepName } catch { }
        $pp = 0
        try { $pp = [int]$script:YandexPrepPercent } catch { }
        if ($pn.Length -gt 40) { $pn = $pn.Substring(0, 37) + '...' }
        if ($pn) {
            if ($pp -gt 0) { return @{ Text = " Загрузка трека Яндекс Музыки: $pn... ($pp%)"; Color = 'Yellow' } }
            return @{ Text = " Загрузка трека Яндекс Музыки: $pn..."; Color = 'Yellow' }
        }
        if ($pp -gt 0) { return @{ Text = " Загрузка трека Яндекс Музыки... ($pp%)"; Color = 'Yellow' } }
        return @{ Text = ' Загрузка трека Яндекс Музыки...'; Color = 'Yellow' }
    }
    if ($script:YandexSearching) { return @{ Text = ' Поиск в Яндекс Музыке...'; Color = 'Yellow' } }
    if ($script:VkPreparing) { return @{ Text = " Загрузка трека VK: $($script:VkPrepPercent)%..."; Color = 'Yellow' } }
    if ($script:VkPlaylistLoading) { return @{ Text = ' Загрузка плейлиста VK...'; Color = 'Yellow' } }
    if ($script:YandexPlaylistLoading) { return @{ Text = ' Загрузка плейлиста Яндекс Музыки...'; Color = 'Yellow' } }
    if ($script:VkLoading) { return @{ Text = ' Загрузка списка из VK...'; Color = 'Yellow' } }
    if ($script:InputBuffer.Length -gt 0) {
        if ($script:Tab -eq 'music') { return @{ Text = " Номер трека: $($script:InputBuffer)_   (Enter - играть, Backspace - стереть)"; Color = 'White' } }
        if ($script:Tab -eq 'vk') { return @{ Text = " Номер трека VK: $($script:InputBuffer)_   (Enter - играть, Backspace - стереть)"; Color = 'White' } }
        if ($script:Tab -eq 'yandex') { return @{ Text = " Номер трека Яндекс Музыки: $($script:InputBuffer)_   (Enter - играть, Backspace - стереть)"; Color = 'White' } }
        return @{ Text = " Номер трека: $($script:InputBuffer)_   (Enter - играть, Backspace - стереть)"; Color = 'White' }
    }
    $tab = $script:Tab
    $src = $script:CurrentSource
    $state = $script:State
    if ($state -eq 'failed' -and $src -and $src -ne $tab) {
        # Ошибка относится к другой вкладке - показываем обычное состояние активной вкладки.
        $state = 'idle'
    }
    if ($tab -eq 'vk' -and ($state -eq 'idle' -or $state -eq 'stopped')) {
        if (-not $script:VkToken) { return @{ Text = ' Вход в VK не выполнен: нажмите K и вставьте токен (подсказка на экране).'; Color = 'Yellow' } }
        if ($state -eq 'stopped' -and $script:WaveActive -and $script:WaveTrack) { return @{ Text = ' Остановлено. Пробел - продолжить волну, W - новая волна.'; Color = 'Gray' } }
        if ($script:VkError) { return @{ Text = " VK: $($script:VkError)."; Color = 'Red' } }
        if ($script:Vk.Count -eq 0 -and $script:VkFilter) { return @{ Text = ' VK: по запросу ничего не найдено. F - изменить запрос, F5 - обновить.'; Color = 'Gray' } }
        if ($script:Vk.Count -eq 0 -and $null -ne $script:VkPlaylistActive) { return @{ Text = ' Плейлист VK пуст. B - выбрать другой плейлист, F5 - обновить.'; Color = 'Gray' } }
        if ($script:Vk.Count -eq 0) { return @{ Text = ' В списке VK нет треков. F5 - обновить, K - сменить токен.'; Color = 'Gray' } }
        if ($state -eq 'stopped') { return @{ Text = ' Остановлено. Нажмите номер трека, Enter, Пробел или W - волна.'; Color = 'Gray' } }
        return @{ Text = ' Выберите трек VK: номер + Enter, Пробел или W - Моя волна.'; Color = 'Gray' }
    }
    if ($tab -eq 'yandex' -and ($state -eq 'idle' -or $state -eq 'stopped')) {
        if ($script:YandexError) { return @{ Text = ' ' + $script:YandexError; Color = 'Red' } }
        if ($null -eq $script:Yandex -or $script:Yandex.Count -eq 0) {
            if ($null -ne $script:YandexPlaylistActive) { return @{ Text = ' В плейлисте нет треков. B - выбрать другой плейлист, F5 - обновить.'; Color = 'Gray' } }
            if ($script:YandexQuery -and $script:YandexSearched) { return @{ Text = ' В Яндекс Музыке ничего не найдено. F - изменить запрос, F5 - повторить поиск.'; Color = 'Gray' } }
            if (-not (Get-YandexToken)) { return @{ Text = ' Яндекс Музыка: F - поиск (превью), K - токен (полные треки и волна).'; Color = 'Yellow' } }
            return @{ Text = ' Яндекс Музыка: нажмите F для поиска или W - Моя волна.'; Color = 'Yellow' }
        }
        if ($state -eq 'stopped' -and $script:YandexWaveActive -and $script:YandexWaveTrack) { return @{ Text = ' Остановлено. Пробел - продолжить волну, W - новая волна.'; Color = 'Gray' } }
        if ($state -eq 'stopped') { return @{ Text = ' Остановлено. Enter, Пробел или номер трека - играть; F - новый поиск, W - волна.'; Color = 'Gray' } }
        return @{ Text = ' Выберите трек Яндекс Музыки: Enter - играть, номер + Enter - по номеру, F - поиск, W - волна.'; Color = 'Gray' }
    }
    if ($tab -eq 'music' -and ($state -eq 'idle' -or $state -eq 'stopped')) {
        if ($script:Music.Count -eq 0) { return @{ Text = ' Плейлист пуст. Положите музыку в папку (O - открыть) и нажмите F5.'; Color = 'Gray' } }
        if ($state -eq 'stopped') { return @{ Text = ' Остановлено. Нажмите номер трека, Enter или Пробел, чтобы играть.'; Color = 'Gray' } }
        return @{ Text = ' Выберите трек: наберите номер и нажмите Enter или Пробел.'; Color = 'Gray' }
    }
    switch ($state) {
        'failed' {
            if ($src -eq 'yandex' -and $script:YandexWaveActive -and $script:YandexWaveHold) {
                $sec = 0
                try { if ($script:YandexWaveRetryAt) { $sec = [int][Math]::Ceiling(($script:YandexWaveRetryAt - $now).TotalSeconds); if ($sec -lt 0) { $sec = 0 } } } catch { $sec = 0 }
                $why = 'нет связи'
                if ($script:YandexWaveErr) { $why = [string]$script:YandexWaveErr }
                $holdColor = 'Yellow'
                if ($why -match 'токен|недействителен|истёк') { $holdColor = 'Red' }
                return @{ Text = " Моя волна: $why Повтор через $sec с (волна остаётся включённой)."; Color = $holdColor }
            }
            if ($src -eq 'vk' -and $script:WaveActive) { return @{ Text = ' Ошибка VK: трек не играет. R - следующий трек волны.'; Color = 'Red' } }
            if ($src -eq 'vk') { return @{ Text = ' Ошибка VK: трек не играет. R - обновить список и повторить.'; Color = 'Red' } }
            if ($src -eq 'yandex' -and $script:YandexWaveActive) { return @{ Text = ' Ошибка Яндекс Музыки: трек не играет. R - следующий трек волны.'; Color = 'Red' } }
            if ($src -eq 'yandex') { return @{ Text = ' Ошибка Яндекс Музыки: трек не играет. R - повторить, выберите другой трек или F - новый поиск.'; Color = 'Red' } }
            if ($src -eq 'music') { return @{ Text = " Ошибка: не удалось воспроизвести файл ($($script:FailedReason)). R - повторить, выберите другой трек."; Color = 'Red' } }
            return @{ Text = " Ошибка: не удалось воспроизвести ($($script:FailedReason)). R - повторить."; Color = 'Red' }
        }
        'paused'       { return @{ Text = ' Пауза. Пробел - продолжить.'; Color = 'Yellow' } }
        'reconnecting' {
            $sec = [int][Math]::Ceiling(($script:ReconnectAt - $now).TotalSeconds)
            if ($sec -lt 0) { $sec = 0 }
            return @{ Text = " Поток прерван ($($script:FailedReason)). Переподключение через $sec с (попытка $($script:ReconnectAttempts) из $($script:MaxReconnect))..."; Color = 'Yellow' }
        }
        'buffering' {
            if ($src -eq 'vk') { return @{ Text = ' Буферизация...'; Color = 'Yellow' } }
            if ($src -eq 'yandex') { return @{ Text = ' Буферизация...'; Color = 'Yellow' } }
            return @{ Text = ' Подготовка к воспроизведению...'; Color = 'Yellow' }
        }
        'starting' {
            if ($src -eq 'vk') { return @{ Text = ' Загрузка трека VK...'; Color = 'Yellow' } }
            if ($src -eq 'yandex') { return @{ Text = ' Загрузка трека Яндекс Музыки...'; Color = 'Yellow' } }
            return @{ Text = ' Открытие файла...'; Color = 'Yellow' }
        }
        'playing' {
            $pos = '00:00'
            try { $pos = Format-Time ([double]$script:Wmp.controls.currentPosition) } catch { }
            if ($script:TrackDuration -gt 0) { return @{ Text = " Играет: $pos / $(Format-Time $script:TrackDuration)"; Color = 'Green' } }
            return @{ Text = " Играет: $pos"; Color = 'Green' }
        }
    }
    return @{ Text = ''; Color = 'Gray' }
}

function Get-ViewSignature {
    $now = Get-Date
    $si = Get-StatusInfo
    $vkItemName = ''
    $vkActive = Get-VkActiveTrack
    if ($vkActive) { $vkItemName = $vkActive.Name }
    $vkTokenLen = 0
    if ($script:VkToken) { $vkTokenLen = $script:VkToken.Length }
    $waveNow = ''
    if ($script:WaveActive -and $script:WaveTrack) { $waveNow = $script:WaveTrack.Name }
    $yaActive = Get-YandexActiveTrack
    $yaItemName = ''
    if ($yaActive) { $yaItemName = $yaActive.Name }
    $yaWaveActive = 0; if ($script:YandexWaveActive) { $yaWaveActive = 1 }
    $yaTokLen = 0; try { $yaTokLen = (Get-YandexToken).Length } catch { }
    $vkPlName = ''; try { if ($null -ne $script:VkPlaylistActive) { $vkPlName = [string]$script:VkPlaylistActive.Title } } catch { }
    $yaPlName = ''; try { if ($null -ne $script:YandexPlaylistActive) { $yaPlName = [string]$script:YandexPlaylistActive.Title } } catch { }
    $parts = @(
        $script:Tab, $script:State, $script:CurrentSource, $script:CurrentIndex, $script:CursorIndex,
        $script:MusicTagLabel, $vkItemName, $script:WaveActive, $script:WaveSource, $waveNow, $script:WaveFailStreak,
        $script:Volume, $script:Muted, $script:InputBuffer, $si.Text,
        $script:Music.Count, $script:Vk.Count, $script:VkLoaded, $script:VkError, $vkTokenLen, $script:VkPreparing, $script:ListTop,
        $script:Yandex.Count, $script:YandexQuery, $script:YandexSearched, $script:YandexSearching, $script:YandexError, $script:YandexPreparing, $yaItemName, $script:YandexPrepName,
        $yaWaveActive, $script:YandexWaveFailStreak, $yaTokLen,
        $script:RepeatMode, $script:ShuffleMode, $script:YandexWaveHold,
        $script:VkFilter, $vkPlName, $yaPlName, [bool]$script:VkPlaylistLoading, [bool]$script:YandexPlaylistLoading
    )
    if ($script:State -eq 'playing' -or $script:State -eq 'paused') {
        try { $parts += [int]$script:Wmp.controls.currentPosition } catch { }
        if ($script:CurrentSource -eq 'music' -or $script:CurrentSource -eq 'vk' -or $script:CurrentSource -eq 'yandex') { $parts += [int]$script:TrackDuration }
    }
    if ($script:State -eq 'starting' -or $script:State -eq 'buffering') {
        try { $parts += [int]$script:Wmp.network.bufferingProgress } catch { }
    }
    try { $parts += [int]([Console]::WindowWidth - 1); $parts += [int][Console]::WindowHeight } catch { }
    return ($parts -join '|')
}

function Get-PlainSignature {
    $now = Get-Date
    $vkItemName = ''
    $vkActive = Get-VkActiveTrack
    if ($vkActive) { $vkItemName = $vkActive.Name }
    $waveNow = ''
    if ($script:WaveActive -and $script:WaveTrack) { $waveNow = $script:WaveTrack.Name }
    $yaActive = Get-YandexActiveTrack
    $yaItemName = ''
    if ($yaActive) { $yaItemName = $yaActive.Name }
    $yaWaveActive = 0; if ($script:YandexWaveActive) { $yaWaveActive = 1 }
    $vkPlName = ''; try { if ($null -ne $script:VkPlaylistActive) { $vkPlName = [string]$script:VkPlaylistActive.Title } } catch { }
    $yaPlName = ''; try { if ($null -ne $script:YandexPlaylistActive) { $yaPlName = [string]$script:YandexPlaylistActive.Title } } catch { }
    $parts = @(
        $script:Tab, $script:State, $script:CurrentSource, $script:CurrentIndex, $script:MusicTagLabel, $vkItemName,
        $script:WaveActive, $script:WaveSource, $waveNow, $script:WaveFailStreak, $script:WaveRecoFailed,
        $script:Vk.Count, $script:VkLoaded, $script:VkError, $script:VkPreparing,
        $script:Yandex.Count, $script:YandexQuery, $script:YandexSearched, $script:YandexSearching, $script:YandexError, $script:YandexPreparing, $yaItemName,
        $yaWaveActive, $script:YandexWaveFailStreak, $script:YandexWaveHold, $script:RepeatMode, $script:ShuffleMode,
        $script:VkFilter, $vkPlName, $yaPlName, [bool]$script:VkPlaylistLoading, [bool]$script:YandexPlaylistLoading,
        $script:Volume, $script:Muted, $script:InputBuffer, $script:FailedReason, $script:ReconnectAttempts
    )
    if ($script:Message -and $now -lt $script:MessageUntil) { $parts += ($script:Message + [string]$script:MessageIsError) }
    if ($script:State -eq 'starting' -or $script:State -eq 'buffering') {
        try { $parts += [int]([int]$script:Wmp.network.bufferingProgress / 10) } catch { }
    }
    return ($parts -join '|')
}

# ============================== Яндекс Музыка ==============================
# Поиск, «Моя волна» (rotor, станция user:onyourwave) и воспроизведение через API Яндекс Музыки.

function ConvertTo-YandexToken {
    # Принимает: сам токен, строку "OAuth <токен>", "Authorization: OAuth <токен>",
    # ссылку с access_token=... или JSON вида "access_token":"...".
    param([string]$Raw)
    if (-not $Raw) { return '' }
    $t = ([string]$Raw).Trim().Trim('"').Trim("'").Trim()
    if (-not $t) { return '' }
    $t = $t -replace '(?i)^authorization\s*:\s*', ''
    $t = $t -replace '(?i)^(oauth|bearer)\s+', ''
    $m = [regex]::Match($t, '(?i)access_token["''\s:=]*([^\s"''&<>]+)')
    if ($m.Success) { $t = $m.Groups[1].Value }
    else {
        $m2 = [regex]::Match($t, '[?&#]access_token=([^&#\s]+)')
        if ($m2.Success) { $t = $m2.Groups[1].Value }
    }
    $t = [Uri]::UnescapeDataString($t).Trim().Trim('"').Trim("'").Trim()
    $t = $t -replace '(?i)^(oauth|bearer)\s+', ''
    if ($t -match '[\s"''<>]') { return '' }
    if ($t.Length -lt 8) { return '' }
    return $t
}

function Get-UnixNow {
    return [long][Math]::Floor(([DateTime]::UtcNow - (New-Object DateTime(1970, 1, 1, 0, 0, 0, [DateTimeKind]::Utc))).TotalSeconds)
}

function ConvertFrom-YandexTokenRaw {
    # Разбирает содержимое yandex-token.txt: JSON {"access_token","refresh_token","expires_at"} или простой токен/строку.
    param([string]$Raw)
    $res = @{ AccessToken = ''; RefreshToken = ''; ExpiresAt = [long]0 }
    if (-not $Raw) { return $res }
    $s = ([string]$Raw).Trim()
    if ($s.StartsWith('{')) {
        try {
            $j = $s | ConvertFrom-Json
            if ($null -ne $j.PSObject.Properties['access_token'] -and $j.access_token) { $res.AccessToken = ConvertTo-YandexToken ([string]$j.access_token) }
            if ($null -ne $j.PSObject.Properties['refresh_token'] -and $j.refresh_token) { $res.RefreshToken = ([string]$j.refresh_token).Trim() }
            if ($null -ne $j.PSObject.Properties['expires_at'] -and $null -ne $j.expires_at) { try { $res.ExpiresAt = [long]$j.expires_at } catch { $res.ExpiresAt = [long]0 } }
        } catch { }
    }
    if (-not $res.AccessToken) { $res.AccessToken = ConvertTo-YandexToken $s }
    return $res
}

function Get-YandexRefreshToken {
    # Refresh-токен есть при входе по коду (или JSON с refresh_token); RADIO_YANDEX_TOKEN отключает автообновление.
    if ($env:RADIO_YANDEX_TOKEN) { return '' }
    $rt = ''
    try { $rt = [string]$script:YandexRefreshToken } catch { $rt = '' }
    return $rt
}

function Test-YandexTokenExpiringSoon {
    if (-not (Get-YandexRefreshToken)) { return $false }
    $exp = [long]0
    try { $exp = [long]$script:YandexTokenExpiresAt } catch { $exp = [long]0 }
    if ($exp -le 0) { return $false }
    return ((Get-UnixNow) -ge ($exp - 86400))
}

function Update-YandexTokenFromDisk {
    # Если yandex-token.txt изменился (например, токен заменили вручную), перечитываем файл без перезапуска.
    if ($env:RADIO_YANDEX_TOKEN) { return }
    $f = ''
    try { $f = [string]$script:YandexTokenFile } catch { $f = '' }
    if (-not $f) { return }
    try {
        if (-not (Test-Path -LiteralPath $f -PathType Leaf)) { return }
        $mt = [IO.File]::GetLastWriteTimeUtc($f)
        if ($mt -eq $script:YandexTokenFileMtime) { return }
        $raw = [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8)
        $info = ConvertFrom-YandexTokenRaw $raw
        if ($info.AccessToken) {
            $script:YandexToken = [string]$info.AccessToken
            $script:YandexRefreshToken = [string]$info.RefreshToken
            $script:YandexTokenExpiresAt = [long]$info.ExpiresAt
        }
        $script:YandexTokenFileMtime = $mt
    } catch { }
}

function Get-YandexToken {
    if ($env:RADIO_YANDEX_TOKEN) { return [string]$env:RADIO_YANDEX_TOKEN }
    try { Update-YandexTokenFromDisk } catch { }
    return [string]$script:YandexToken
}

function Get-SavedYandexToken {
    $f = [string]$script:YandexTokenFile
    if (-not $f -or -not (Test-Path -LiteralPath $f -PathType Leaf)) { return '' }
    try { $raw = [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8); return [string](ConvertFrom-YandexTokenRaw $raw).AccessToken } catch { return '' }
}

function Save-YandexAuth {
    # Сохраняет access_token (+ refresh_token и срок действия) в yandex-token.txt: JSON, если есть refresh_token.
    param([string]$AccessToken, [string]$RefreshToken = '', [long]$ExpiresIn = 0)
    $tok = ConvertTo-YandexToken $AccessToken
    if (-not $tok) { return '' }
    $script:YandexToken = $tok
    $script:YandexLikesLoaded = $false
    $script:YandexLikedList = $null
    if ($RefreshToken) { $script:YandexRefreshToken = ([string]$RefreshToken).Trim() }
    if ($ExpiresIn -gt 0) { $script:YandexTokenExpiresAt = (Get-UnixNow) + [long]$ExpiresIn }
    elseif (-not $script:YandexTokenExpiresAt) { $script:YandexTokenExpiresAt = [long]0 }
    $script:YandexSaveError = ''
    try {
        $f = [string]$script:YandexTokenFile
        if ($script:YandexRefreshToken) {
            $obj = @{ access_token = $tok; refresh_token = [string]$script:YandexRefreshToken }
            if ($script:YandexTokenExpiresAt -gt 0) { $obj.expires_at = [long]$script:YandexTokenExpiresAt }
            $out = ($obj | ConvertTo-Json -Compress)
        } else { $out = $tok }
        [IO.File]::WriteAllText($f, $out, (New-Object System.Text.UTF8Encoding($false)))
        if (Test-Path -LiteralPath $f) { try { $script:YandexTokenFileMtime = [IO.File]::GetLastWriteTimeUtc($f) } catch { } }
    } catch { $script:YandexSaveError = $_.Exception.Message }
    try { Clear-YandexCacheAll } catch { }
    return $tok
}

function Set-YandexToken {
    param([string]$Raw)
    $info = ConvertFrom-YandexTokenRaw $Raw
    $tok = [string]$info.AccessToken
    if (-not $tok) { return '' }
    $script:YandexToken = $tok
    $script:YandexRefreshToken = [string]$info.RefreshToken
    $script:YandexTokenExpiresAt = [long]$info.ExpiresAt
    $script:YandexLikesLoaded = $false
    $script:YandexLikedList = $null
    # Другой токен - другая волна: не тянем queue/историю от прежнего токена.
    $script:YandexWaveLastTrackId = ''
    $script:YandexWaveBatchId = ''
    $script:YandexWaveSeenKey = ''
    $script:YandexUid = ''
    $script:YandexPlayingKey = ''
    $script:YandexPlaylists = [System.Collections.Generic.List[object]]::new()
    $script:YandexPlaylistsLoaded = $false
    $script:YandexPlaylistsError = ''
    $script:YandexSaveError = ''
    try {
        $f = [string]$script:YandexTokenFile
        if ($script:YandexRefreshToken) {
            $obj = @{ access_token = $tok; refresh_token = [string]$script:YandexRefreshToken }
            if ($script:YandexTokenExpiresAt -gt 0) { $obj.expires_at = [long]$script:YandexTokenExpiresAt }
            $out = ($obj | ConvertTo-Json -Compress)
        } else { $out = $tok }
        [IO.File]::WriteAllText($f, $out, (New-Object System.Text.UTF8Encoding($false)))
        if (Test-Path -LiteralPath $f) { try { $script:YandexTokenFileMtime = [IO.File]::GetLastWriteTimeUtc($f) } catch { } }
    } catch { $script:YandexSaveError = $_.Exception.Message }
    try { Clear-YandexCacheAll } catch { }
    return $tok
}

function Get-YandexOAuthBase {
    $b = 'https://oauth.yandex.ru'
    try { if ($script:YandexOAuthBase) { $b = [string]$script:YandexOAuthBase } } catch { }
    return $b.TrimEnd('/')
}

function Get-YandexOAuthClientId {
    # Публичный client_id официального Android-приложения Яндекс Музыки (используется для входа по коду и продления токена).
    $v = '23cabbbdc6cd418abb4b39c32c41195d'
    try { if ($script:YandexOAuthClientId) { $v = [string]$script:YandexOAuthClientId } } catch { }
    return $v
}

function Get-YandexOAuthClientSecret {
    $v = '53bc75238f0c4d08a118e51fe9203300'
    try { if ($script:YandexOAuthClientSecret) { $v = [string]$script:YandexOAuthClientSecret } } catch { }
    return $v
}

function Invoke-YandexOAuthRequest {
    # POST application/x-www-form-urlencoded на oauth.yandex.ru (device/code, token).
    # Возвращает @{ Ok; Status; Data; Error; Description }.
    param([string]$Path, [hashtable]$Fields, [int]$TimeoutMs = 15000)
    $url = (Get-YandexOAuthBase) + $Path
    $pairs = @()
    if ($Fields) { foreach ($k in $Fields.Keys) { $pairs += ([Uri]::EscapeDataString([string]$k) + '=' + [Uri]::EscapeDataString([string]$Fields[$k])) } }
    $body = $pairs -join '&'
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    $hc = 0; $text = ''; $netErr = $false
    try {
        $req = [System.Net.HttpWebRequest]::Create($url)
        $req.Method = 'POST'
        $req.ContentType = 'application/x-www-form-urlencoded'
        $req.Accept = 'application/json'
        $req.Timeout = $TimeoutMs
        $req.ReadWriteTimeout = $TimeoutMs
        $req.UserAgent = 'Yandex-Music-API'
        $bytes = [Text.Encoding]::UTF8.GetBytes($body)
        $req.ContentLength = $bytes.Length
        $rs = $req.GetRequestStream()
        try { $rs.Write($bytes, 0, $bytes.Length) } finally { $rs.Close() }
        $resp = $req.GetResponse()
        try {
            $hc = [int]$resp.StatusCode
            $sr = New-Object System.IO.StreamReader($resp.GetResponseStream(), [Text.Encoding]::UTF8)
            try { $text = $sr.ReadToEnd() } finally { $sr.Close() }
        } finally { $resp.Close() }
    } catch [System.Net.WebException] {
        $we = $_.Exception
        if ($we.Response) {
            try {
                $hc = [int]$we.Response.StatusCode
                $sr = New-Object System.IO.StreamReader($we.Response.GetResponseStream(), [Text.Encoding]::UTF8)
                try { $text = $sr.ReadToEnd() } finally { $sr.Close() }
                $we.Response.Close()
            } catch { }
            if ($hc -eq 0) { $netErr = $true }
        } else { $netErr = $true }
    } catch [System.IO.IOException] { $netErr = $true }
    $json = $null
    try { if ($text -and $text.Trim()) { $json = $text | ConvertFrom-Json } } catch { $json = $null }
    if (-not $netErr -and $hc -ge 200 -and $hc -lt 300 -and $null -ne $json) {
        return @{ Ok = $true; Status = $hc; Data = $json; Error = ''; Description = '' }
    }
    $err = ''; $desc = ''
    try {
        if ($null -ne $json) {
            if ($null -ne $json.PSObject.Properties['error'] -and $json.error) { $err = [string]$json.error }
            if ($null -ne $json.PSObject.Properties['error_description'] -and $json.error_description) { $desc = [string]$json.error_description }
        }
    } catch { }
    if ($netErr -or $hc -eq 0) {
        $err = 'network'
        if (-not $desc) { $desc = 'нет связи с сервером авторизации Яндекса (проверьте интернет).' }
    } elseif (-not $err -and $hc -ge 200 -and $hc -lt 300) {
        $err = 'bad_response'
        if (-not $desc) { $desc = 'не удалось разобрать ответ сервера авторизации Яндекса.' }
    } elseif (-not $err) {
        $err = 'http_' + $hc
        if (-not $desc) { $desc = 'сервер авторизации Яндекса вернул ошибку HTTP ' + $hc + '.' }
    }
    return @{ Ok = $false; Status = $hc; Data = $null; Error = $err; Description = $desc }
}

function Invoke-YandexTokenRefresh {
    # Продлевает access_token по refresh_token (вход по коду) — автоматически, без участия пользователя.
    $rt = Get-YandexRefreshToken
    if (-not $rt) { return $false }
    $r = Invoke-YandexOAuthRequest -Path '/token' -Fields @{
        grant_type = 'refresh_token'; refresh_token = $rt
        client_id = (Get-YandexOAuthClientId); client_secret = (Get-YandexOAuthClientSecret)
    }
    if (-not $r.Ok -or $null -eq $r.Data) { return $false }
    $d = $r.Data
    $at = ''
    try { if ($null -ne $d.PSObject.Properties['access_token'] -and $d.access_token) { $at = [string]$d.access_token } } catch { }
    if (-not $at) { return $false }
    $newRt = $rt
    try { if ($null -ne $d.PSObject.Properties['refresh_token'] -and $d.refresh_token) { $newRt = [string]$d.refresh_token } } catch { }
    $exp = [long]0
    try { if ($null -ne $d.PSObject.Properties['expires_in'] -and $null -ne $d.expires_in) { $exp = [long]$d.expires_in } } catch { $exp = [long]0 }
    $saved = Save-YandexAuth -AccessToken $at -RefreshToken $newRt -ExpiresIn $exp
    return [bool]$saved
}

function Start-YandexDeviceAuth {
    # Шаг 1 входа по коду: получает device_code и код для пользователя (oauth.yandex.ru/device/code).
    $dev = -join ((48..57) + (65..90) + (97..122) | Get-Random -Count 10 | ForEach-Object { [char]$_ })
    $r = Invoke-YandexOAuthRequest -Path '/device/code' -Fields @{
        client_id = (Get-YandexOAuthClientId); device_id = $dev; device_name = 'RadioPlayer'
    }
    if (-not $r.Ok) { throw ('не удалось начать вход по коду: ' + [string]$r.Description) }
    $d = $r.Data
    $dc = ''; $uc = ''; $vu = ''
    try { if ($null -ne $d.PSObject.Properties['device_code'] -and $d.device_code) { $dc = [string]$d.device_code } } catch { }
    try { if ($null -ne $d.PSObject.Properties['user_code'] -and $d.user_code) { $uc = [string]$d.user_code } } catch { }
    try { if ($null -ne $d.PSObject.Properties['verification_url'] -and $d.verification_url) { $vu = [string]$d.verification_url } } catch { }
    if (-not $vu) { $vu = 'https://ya.ru/device' }
    $iv = 5
    try { if ($null -ne $d.PSObject.Properties['interval'] -and $d.interval) { $iv = [int]$d.interval } } catch { }
    if ($iv -lt 1) { $iv = 1 }
    $ex = 300
    try { if ($null -ne $d.PSObject.Properties['expires_in'] -and $d.expires_in) { $ex = [int]$d.expires_in } } catch { }
    if (-not $dc -or -not $uc) { throw 'сервер авторизации Яндекса вернул неполный код устройства.' }
    return @{ DeviceCode = $dc; UserCode = $uc; VerificationUrl = $vu; Interval = $iv; ExpiresIn = $ex }
}

function Invoke-YandexDeviceAuthFlow {
    # Вход по коду (OAuth Device Flow): сразу выдаёт access_token + refresh_token, поэтому токен потом продлевается сам
    # (перед истечением срока и при ответе 401), и "Моя волна" может работать постоянно.
    # В UI-режиме показывает панель-инструкцию: Enter - открыть браузер, Tab - вставить токен вручную, Esc - отмена.
    param([int]$MaxPolls = 0)
    $script:InputBuffer = ''
    $uiMode = ($script:UseUi -and $script:Interactive)
    $code = $null
    $startError = ''
    try { $code = Start-YandexDeviceAuth } catch {
        $startError = [string]$_.Exception.Message
        if (-not $uiMode) {
            Set-Message ('Яндекс Музыка: ' + $startError) -DurationSeconds 8 -IsError
            $script:RedrawRequested = $true
            return $false
        }
    }
    $title = 'Яндекс Музыка - аккаунт'
    $hotkeys = 'Enter: открыть браузер . Tab: вставить токен . Esc: отмена'
    $status = 'Ожидаю подтверждение в браузере.'
    $statusColor = 'Yellow'
    if (-not $code) { $status = 'Не удалось начать вход по коду. Tab - вставить токен, Enter - повторить.'; $statusColor = 'Red' }
    $buildLines = {
        $ls = New-Object System.Collections.Generic.List[string]
        if ($code) {
            $ls.Add('1. Нажми Enter или открой в браузере ' + [string]$code.VerificationUrl)
            $ls.Add('2. Введи в браузере код ' + [string]$code.UserCode)
            $ls.Add('3. Подтверди вход в браузере. Здесь дождись статуса.')
        } else {
            $ls.Add('Не удалось начать вход по коду: ' + $startError)
            $ls.Add('Проверьте интернет или нажмите Tab, чтобы вставить токен вручную.')
        }
        return ,$ls
    }
    $uiLine = $false
    if ($uiMode) {
        $initLines = & $buildLines
        Show-AuthPanel -Title $title -Lines $initLines -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
    } else {
        $line = ''
        if ($code) { $line = ' Вход в Яндекс Музыку: откройте ' + [string]$code.VerificationUrl + ' и введите код ' + [string]$code.UserCode + ' (ожидание подтверждения, Esc - отмена)' }
        if ($script:UseUi -and $script:Interactive) {
            try {
                $wh = [Console]::WindowHeight; $ww = [Console]::WindowWidth
                if ($wh -ge 1 -and $ww -ge 4) {
                    $maxW = [Math]::Max(1, $ww - 1)
                    $t2 = $line; if ($t2.Length -gt $maxW) { $t2 = $t2.Substring(0, $maxW) }
                    [Console]::SetCursorPosition(0, $wh - 1)
                    [Console]::ResetColor()
                    [Console]::ForegroundColor = [ConsoleColor]::Yellow
                    [Console]::Write($t2.PadRight($maxW))
                    [Console]::ResetColor()
                    $uiLine = $true
                }
            } catch { $uiLine = $false }
        } elseif (-not $script:UseUi) { try { [Console]::WriteLine($line) } catch { } }
    }
    $deadline = (Get-Date).AddSeconds(300)
    $interval = 1
    if ($code) {
        $deadline = (Get-Date).AddSeconds([int]$code.ExpiresIn)
        $interval = [int]$code.Interval
        if ($interval -lt 1) { $interval = 1 }
    }
    $polls = 0; $result = $null; $cancelled = $false; $manualOk = $false; $errText = ''
    while ($true) {
        if (-not $code) {
            if (-not $uiMode) { break }
            # Ждём действий пользователя: Esc - отмена, Tab - ручной токен, Enter - повторить получение кода.
            $ev = $null
            try { $ev = Get-ConsoleInputEvent } catch { $ev = $null }
            if ($null -eq $ev) { Start-Sleep -Milliseconds 40; continue }
            if ($ev.Kind -ne 'key') { continue }
            $ki = $ev.Key
            if ($ki.Key -eq [ConsoleKey]::Escape) { $cancelled = $true; break }
            if ($ki.Key -eq [ConsoleKey]::Tab) {
                $ml = Read-ConsolePrompt 'Токен Яндекса (Enter - отмена):'
                if ($null -ne $ml -and ([string]$ml).Trim()) {
                    if (Complete-YandexTokenPaste -Raw ([string]$ml)) { $manualOk = $true; break }
                    $status = 'Токен не распознан. Попробуйте ещё раз (Tab) или откройте браузер (Enter).'; $statusColor = 'Red'
                }
                $lsNow = & $buildLines
                Show-AuthPanel -Title $title -Lines $lsNow -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
                continue
            }
            if ($ki.Key -eq [ConsoleKey]::Enter) {
                try {
                    $code = Start-YandexDeviceAuth
                    $startError = ''
                    $deadline = (Get-Date).AddSeconds([int]$code.ExpiresIn)
                    $interval = [int]$code.Interval
                    if ($interval -lt 1) { $interval = 1 }
                    $status = 'Ожидаю подтверждение в браузере.'; $statusColor = 'Yellow'
                } catch {
                    $startError = [string]$_.Exception.Message
                    $status = 'Не удалось начать вход по коду. Tab - вставить токен, Enter - повторить.'; $statusColor = 'Red'
                }
                $lsNow = & $buildLines
                Show-AuthPanel -Title $title -Lines $lsNow -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
                continue
            }
            continue
        }
        if ((Get-Date) -ge $deadline) { break }
        $waitUntil = (Get-Date).AddSeconds($interval)
        while ((Get-Date) -lt $waitUntil) {
            if ($uiMode) {
                $ev = $null
                try { $ev = Get-ConsoleInputEvent } catch { $ev = $null }
                while ($null -ne $ev) {
                    if ($ev.Kind -eq 'key') {
                        $ki = $ev.Key
                        if ($ki.Key -eq [ConsoleKey]::Escape) { $cancelled = $true; break }
                        elseif ($ki.Key -eq [ConsoleKey]::Tab) {
                            $ml = Read-ConsolePrompt 'Токен Яндекса (Enter - отмена):'
                            if ($null -ne $ml -and ([string]$ml).Trim()) {
                                if (Complete-YandexTokenPaste -Raw ([string]$ml)) { $manualOk = $true; break }
                                $status = 'Токен не распознан. Попробуйте ещё раз (Tab) или откройте браузер (Enter).'; $statusColor = 'Red'
                            }
                            $lsNow = & $buildLines
                            Show-AuthPanel -Title $title -Lines $lsNow -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
                        }
                        elseif ($ki.Key -eq [ConsoleKey]::Enter) {
                            if (Open-UrlInBrowser ([string]$code.VerificationUrl)) {
                                $status = 'Браузер открыт. Ожидаю подтверждение в браузере.'; $statusColor = 'Yellow'
                            } else {
                                $status = 'Не удалось открыть браузер. Откройте вручную: ' + [string]$code.VerificationUrl; $statusColor = 'Red'
                            }
                            $lsNow = & $buildLines
                            Show-AuthPanel -Title $title -Lines $lsNow -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
                        }
                    }
                    if ($cancelled -or $manualOk) { break }
                    $ev = Get-ConsoleInputEvent
                }
                if ($cancelled -or $manualOk) { break }
            }
            Start-Sleep -Milliseconds 40
        }
        if ($cancelled -or $manualOk) { break }
        if ((Get-Date) -ge $deadline) { break }
        $polls++
        $r = Invoke-YandexOAuthRequest -Path '/token' -Fields @{
            grant_type = 'device_code'; code = [string]$code.DeviceCode
            client_id = (Get-YandexOAuthClientId); client_secret = (Get-YandexOAuthClientSecret)
        }
        if ($r.Ok) { $result = $r.Data; break }
        $er = [string]$r.Error
        if ($er -eq 'authorization_pending') {
            if ($uiMode) { $status = 'Ожидаю подтверждение в браузере.'; $statusColor = 'Yellow' }
        }
        elseif ($er -eq 'slow_down') {
            $interval += 5
            if ($uiMode) { $status = 'Ожидаю подтверждение в браузере...'; $statusColor = 'Yellow' }
        }
        elseif ($er -eq 'expired_token') { $errText = 'код входа истёк, нажмите K и получите новый код.'; break }
        elseif ($er -eq 'access_denied') { $errText = 'вход отклонён.'; break }
        else { $errText = [string]$r.Description; if (-not $errText) { $errText = 'ошибка входа по коду (' + $er + ').' }; break }
        if ($MaxPolls -gt 0 -and $polls -ge $MaxPolls) { break }
    }
    if ($uiMode) {
        try { [Console]::CursorVisible = $false } catch { }
    } elseif ($uiLine) { try { [Console]::CursorVisible = $false } catch { } }
    $script:RedrawRequested = $true
    if ($manualOk) { return $true }
    if (-not $result) {
        if ($cancelled) { Set-Message 'Вход по коду отменён.' -DurationSeconds 3 }
        elseif ($errText) { Set-Message ('Яндекс Музыка: вход по коду: ' + $errText) -DurationSeconds 8 -IsError }
        elseif ($MaxPolls -le 0) { Set-Message 'Яндекс Музыка: время ожидания входа по коду истекло. Нажмите K и повторите.' -DurationSeconds 8 -IsError }
        return $false
    }
    $at = ''; $rt = ''; $exp = [long]0
    try { if ($null -ne $result.PSObject.Properties['access_token'] -and $result.access_token) { $at = [string]$result.access_token } } catch { }
    try { if ($null -ne $result.PSObject.Properties['refresh_token'] -and $result.refresh_token) { $rt = [string]$result.refresh_token } } catch { }
    try { if ($null -ne $result.PSObject.Properties['expires_in'] -and $null -ne $result.expires_in) { $exp = [long]$result.expires_in } } catch { $exp = [long]0 }
    $tok = Save-YandexAuth -AccessToken $at -RefreshToken $rt -ExpiresIn $exp
    if (-not $tok) {
        Set-Message 'Яндекс Музыка: сервер входа не вернул токен. Попробуйте ещё раз (K).' -DurationSeconds 8 -IsError
        return $false
    }
    # Новый вход - начинаем волну для нового токена с чистого листа (без queue от старого).
    $script:YandexWaveLastTrackId = ''
    $script:YandexWaveBatchId = ''
    $script:YandexWaveSeenKey = ''
    $script:YandexUid = ''
    $script:YandexPlayingKey = ''
    $script:YandexPlaylists = [System.Collections.Generic.List[object]]::new()
    $script:YandexPlaylistsLoaded = $false
    $script:YandexPlaylistsError = ''
    $script:YandexLikesLoaded = $false
    $script:YandexLikedList = $null
    try { [void](Invoke-YandexApi -Path '/account/status') } catch { }
    if ($script:YandexSaveError) { Set-Message ('Вход выполнен, но токен не сохранён в yandex-token.txt: ' + $script:YandexSaveError) -DurationSeconds 8 -IsError }
    elseif ($rt) { Set-Message 'Вход выполнен: токен сохранён, срок действия продлевается автоматически.' -DurationSeconds 5 }
    else { Set-Message 'Вход выполнен: токен Яндекс Музыки сохранён.' -DurationSeconds 4 }
    Resume-YandexWaveAfterAuth
    if ($script:Tab -eq 'yandex') { try { Enter-YandexTab } catch { } }
    return $true
}
function Resume-YandexWaveAfterAuth {
    # После входа/обновления токена «Моя волна», ждавшая повтор, пробует продолжить сразу.
    try {
        if ($script:YandexWaveActive -and $script:YandexWaveHold) {
            $script:YandexWaveRetryAt = (Get-Date)
            $script:YandexWaveRetryCount = 0
        }
    } catch { }
}

function Initialize-YandexReadme {
    $f = [string]$script:YandexReadmeFile
    if (-not $f) { return }
    if (Test-Path -LiteralPath $f -PathType Leaf) { return }
    $lines = @(
        'Яндекс Музыка в Radio.ps1 — как войти и как это работает',
        '',
        'Способ 1 (рекомендуется) — окно входа по OAuth-ссылке (способ 2):',
        '1. Запустите Radio.cmd, перейдите на вкладку "Яндекс Музыка" (Tab) и нажмите K.',
        '2. Откроется окно входа: нажмите Enter — браузер откроет OAuth-ссылку из способа 2:',
        '   https://oauth.yandex.ru/authorize?response_type=token&client_id=c0ebe342af7d48fbbbfd0e84532a2b50',
        '   (если эта ссылка выдаёт ошибку приложения, попробуйте вторую:',
        '   https://oauth.yandex.ru/authorize?response_type=token&client_id=23cabbbdc6cd418abb4b39c32c41195d).',
        '3. Войдите в Яндекс-аккаунт и разрешите доступ приложению.',
        '4. Скопируйте из адресной строки значение access_token=... (всё до знака &) или всю ссылку.',
        '5. Нажмите в окне входа Tab и вставьте токен (Enter).',
        '   В окне входа: Enter - открыть браузер, Tab - вставить токен вручную, Esc - отмена.',
        '   Токен сохраняется в yandex-token.txt; срок действия OAuth-токена около года.',
        '',
        'Способ 2 — автоматический вход по коду (OAuth Device Flow, refresh-токен; консольный режим -NoUi):',
        '1. Запустите Radio.ps1 -NoUi, перейдите на вкладку "Яндекс Музыка" (Tab) и нажмите K.',
        '2. В строке ввода введите: код   (и нажмите Enter).',
        '3. Внизу появится ссылка https://ya.ru/device и код (например, ab12cd34).',
        '4. Откройте ссылку в браузере, войдите в свой Яндекс-аккаунт и введите этот код.',
        '5. Плеер сам получит токен и сохранит его в yandex-token.txt вместе с refresh-токеном.',
        '   Срок действия токена продлевается автоматически (перед истечением и при ответе 401),',
        '   поэтому токен не "заканчивается" и "Моя волна" может работать постоянно.',
        '   (Вход по коду работает, пока страница подтверждения открыта; код действует 5 минут.)',
        '',
        'Способ 3 — взять токен из сайта music.yandex.ru (F12 -> Сеть -> Заголовки запроса):',
        '   найдите "Authorization: OAuth y0_..." и скопируйте значение после "OAuth ".',
        '',
        'Ввод токена вручную: Radio.cmd -> вкладка "Яндекс Музыка" (Tab) -> K -> Tab (вставить токен) -> Enter.',
        'Можно вставить и JSON вида {"access_token":"...","refresh_token":"...","expires_at":...} — тогда',
        'плеер тоже сможет продлевать токен сам. Токен хранится в yandex-token.txt рядом со скриптом.',
        'Если заменить yandex-token.txt вручную, плеер подхватит новый токен без перезапуска.',
        '',
        'Что умеет вкладка:',
        '- F (или /) — поиск треков (до 20); Enter — играть; номер + Enter — по номеру; F5 — повторить.',
        '  Поиск работает и без токена, но без токена Яндекс отдаёт только 30-секундные превью.',
        '- W — "Моя волна" (персональная волна Яндекс Музыки): бесконечная очередь треков,',
        '  следующие порции подгружаются автоматически. Если связь пропала или токен истёк —',
        '  волна не выключается, а повторяет попытку (3, 6, 12, 24, 48, 60 с) и продолжает играть.',
        '  Волна каждый раз разная на одном токене: продолжение цепочки (queue + фидбек), смена',
        '  настроек станции (настроение/разнообразие) и пропуск недавно игравших треков (до 100).',
        '- B — ваши плейлисты Яндекс Музыки (отдельное окно: стрелки/PgUp/PgDn/колесо - выбор, Enter - загрузить, F5 - обновить, Esc или B - закрыть).',
        '- K — окно входа в аккаунт: Enter открыть браузер (OAuth-ссылка), Tab вставить токен, Esc отмена.',
        '- При входе на вкладку с токеном автоматически показываются лайкнутые треки ("Мне нравится");',
        '  F5 на этом списке перезагружает его с сервера.',
        '- E — повтор (весь список -> один текущий трек -> выкл), Z — перемешивание (вперемешку).',
        '- Треки кэшируются в %TEMP%\PsRadioYandexCache (12 часов).',
        '',
        'Клавиши и действия (буквы работают и в русской раскладке):',
        '- Tab — сменить вкладку (Плейлист / VK Музыка / Яндекс Музыка).',
        '- Enter или цифры + Enter — играть выбранный трек или трек по номеру (Backspace — стереть номер).',
        '- <- / -> (или N / P) — предыдущий / следующий трек; Пробел — пауза/продолжить; S — стоп; R — заново.',
        '- M — без звука; E — повтор; Z — перемешивание; C — стиль обложки; L — текст песни (L или Esc — выход).',
        '- Громкость: Вверх/Вниз, +/-, Alt+Up/Alt+Down — по 1%; Alt+колесо мыши — по 5%.',
        '- Колесо мыши — прокрутка списка текущей вкладки и окна плейлистов по одному пункту за щелчок.',
        '- O — открыть папку с музыкой; F5 — обновить; T — свернуть в трей/показать окно;',
        '  Esc — стоп (если играет) или выход (если остановлено); Q или Ctrl+C — выход; F1 или ? — полная справка.',
        '',
        'Меню значка в трее (правый клик; левый или двойной клик — показать окно):',
        'Показать окно (Alt+T), Пауза/Продолжить (Alt+Space), Следующий трек (Alt+L),',
        'Предыдущий трек (Alt+J), Стоп (Alt+S), Заново (Alt+G), Громче (+1%) (Alt+Up),',
        'Тише (-1%) (Alt+Down), Без звука (Alt+M), Моя волна (Alt+W),',
        'Сменить стиль обложки (Alt+C), Выход. Сочетания Alt+... работают всегда, даже из трея.'
    )
    try { [IO.File]::WriteAllText($f, (($lines -join "`r`n") + "`r`n"), (New-Object System.Text.UTF8Encoding($false))) } catch { }
}

function Invoke-YandexApi {
    # GET к api.music.yandex.net; возвращает разобранный JSON, ошибки переводит в понятные сообщения.
    # Если срок токена истекает или получен 401, а есть refresh_token (вход по коду), токен продлевается сам и запрос повторяется.
    param([string]$Path, [switch]$RequireAuth, [int]$TimeoutMs = 15000)
    $base = ''
    try { $base = [string]$script:YandexApiBase } catch { }
    if (-not $base) { $base = 'https://api.music.yandex.net' }
    $url = $base.TrimEnd('/') + $Path
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    $refreshed = $false
    $preChecked = $false
    while ($true) {
        $tok = ''
        try { $tok = Get-YandexToken } catch { $tok = '' }
        if (-not $tok) {
            if (-not $refreshed -and (Get-YandexRefreshToken)) {
                $refreshed = $true
                if (Invoke-YandexTokenRefresh) { continue }
            }
            if ($RequireAuth) { throw 'нужен токен Яндекс Музыки (нажмите K и вставьте токен, см. YANDEX-README.txt).' }
        } elseif (-not $preChecked -and (Test-YandexTokenExpiringSoon)) {
            $preChecked = $true
            if (-not $refreshed) {
                $refreshed = $true
                if (Invoke-YandexTokenRefresh) { continue }
            }
        }
        $text = ''; $code = 0; $hc = 0; $bt = ''; $weStatus = $null; $netErr = $false
        try {
            $req = [System.Net.HttpWebRequest]::Create($url)
            $req.Method = 'GET'
            $req.Timeout = $TimeoutMs
            $req.ReadWriteTimeout = $TimeoutMs
            $req.UserAgent = 'Yandex-Music-API'
            $req.Accept = 'application/json'
            try { $req.Headers['X-Yandex-Music-Client'] = 'WindowsPhone/3.20.1' } catch { }
            if ($tok) { try { $req.Headers['Authorization'] = 'OAuth ' + $tok } catch { } }
            try { $req.ServicePoint.Expect100Continue = $false } catch { }
            $resp = $req.GetResponse()
            try {
                $code = [int]$resp.StatusCode
                $sr = New-Object System.IO.StreamReader($resp.GetResponseStream(), [Text.Encoding]::UTF8)
                try { $text = $sr.ReadToEnd() } finally { $sr.Close() }
            } finally { $resp.Close() }
        } catch [System.Net.WebException] {
            $we = $_.Exception
            $weStatus = $we.Status
            try {
                if ($we.Response) {
                    $hc = [int]$we.Response.StatusCode
                    try {
                        $sr2 = New-Object System.IO.StreamReader($we.Response.GetResponseStream(), [Text.Encoding]::UTF8)
                        try { $bt = $sr2.ReadToEnd() } finally { $sr2.Close() }
                    } catch { }
                    try { $we.Response.Close() } catch { }
                }
            } catch { }
        } catch [System.IO.IOException] {
            $netErr = $true
        }
        if ($hc -eq 401 -and $tok -and -not $refreshed -and (Get-YandexRefreshToken)) {
            $refreshed = $true
            if (Invoke-YandexTokenRefresh) { continue }
        }
        if ($hc -gt 0) {
            if ($hc -eq 401) { throw 'токен Яндекс Музыки недействителен или истёк (нажмите K: введите "код" для автоматического входа или вставьте новый токен).' }
            if ($hc -eq 403) { throw 'доступ запрещён (проверьте токен Яндекс Музыки).' }
            if ($hc -eq 404) { throw 'не найдено на Яндекс Музыке (HTTP 404).' }
            if ($hc -eq 429) { throw 'слишком много запросов к Яндекс Музыке, повторите позже.' }
            $em = ''
            try { $eo = $bt | ConvertFrom-Json; if ($null -ne $eo -and $null -ne $eo.PSObject.Properties['error'] -and $null -ne $eo.error -and $null -ne $eo.error.PSObject.Properties['message'] -and $eo.error.message) { $em = [string]$eo.error.message } } catch { }
            if ($em) { throw ('Яндекс Музыка: ' + $em) }
            throw ('Яндекс Музыка вернула ошибку HTTP ' + $hc + '.')
        }
        if ($netErr) { throw 'нет связи с Яндекс Музыкой (проверьте интернет).' }
        if ($null -ne $weStatus) {
            if ($weStatus -eq [System.Net.WebExceptionStatus]::Timeout) { throw 'Яндекс Музыка не отвечает (превышено время ожидания).' }
            throw 'нет связи с Яндекс Музыкой (проверьте интернет).'
        }
        if (-not $text -or -not $text.Trim()) { throw 'Яндекс Музыка вернула пустой ответ.' }
        try { $data = $text | ConvertFrom-Json } catch { throw 'не удалось разобрать ответ Яндекс Музыки.' }
        if ($null -ne $data -and $null -ne $data.PSObject.Properties['error'] -and $null -ne $data.error) {
            $em = ''
            if ($data.error -is [string]) { $em = [string]$data.error }
            else { try { if ($null -ne $data.error.PSObject.Properties['message'] -and $data.error.message) { $em = [string]$data.error.message } } catch { } }
            if (-not $em) { $em = 'ошибка запроса' }
            throw ('Яндекс Музыка: ' + $em)
        }
        return $data
    }
}

function Get-YandexCoverUrl {
    param([string]$Uri)
    if (-not $Uri) { return '' }
    $u = ([string]$Uri).Trim()
    if (-not $u) { return '' }
    $u = $u.Replace('%%', '400x400')
    if ($u.StartsWith('//')) { return 'https:' + $u }
    if ($u -match '^https?://') { return $u }
    return 'https://' + $u.TrimStart('/')
}

function ConvertTo-YandexTrack {
    # Преобразует объект трека из ответа Яндекс Музыки в элемент списка вкладки.
    param($T)
    if ($null -eq $T) { return $null }
    $id = ''
    try { if ($null -ne $T.PSObject.Properties['id'] -and $null -ne $T.id) { $id = [string]$T.id } } catch { }
    $id = $id.Trim()
    if ($id -notmatch '^[0-9]+$') { return $null }
    $title = ''
    try { if ($null -ne $T.PSObject.Properties['title'] -and $T.title) { $title = (([string]$T.title) -replace '\s+', ' ').Trim() } } catch { }
    if (-not $title) { $title = $id }
    $artists = @()
    try {
        if ($null -ne $T.PSObject.Properties['artists'] -and $null -ne $T.artists) {
            foreach ($a in @($T.artists)) { if ($a -and $null -ne $a.PSObject.Properties['name'] -and $a.name) { $artists += ([string]$a.name).Trim() } }
        }
    } catch { }
    $artist = ($artists -join ', ')
    $name = $title
    if ($artist) { $name = $artist + ' - ' + $title }
    $albumId = ''; $albumsTitle = ''; $albumCover = ''
    try {
        if ($null -ne $T.PSObject.Properties['albums'] -and $null -ne $T.albums) {
            $al = @($T.albums)
            if ($al.Count -gt 0 -and $null -ne $al[0]) {
                if ($null -ne $al[0].PSObject.Properties['id'] -and $null -ne $al[0].id) { $albumId = ([string]$al[0].id).Trim() }
                if ($null -ne $al[0].PSObject.Properties['title'] -and $al[0].title) { $albumsTitle = [string]$al[0].title }
                if ($null -ne $al[0].PSObject.Properties['coverUri'] -and $al[0].coverUri) { $albumCover = [string]$al[0].coverUri }
            }
        }
    } catch { }
    $cover = $albumCover
    if (-not $cover) { try { if ($null -ne $T.PSObject.Properties['coverUri'] -and $T.coverUri) { $cover = [string]$T.coverUri } } catch { } }
    if (-not $cover) { try { if ($null -ne $T.PSObject.Properties['ogImage'] -and $T.ogImage) { $cover = [string]$T.ogImage } } catch { } }
    $dur = 0.0
    try { if ($null -ne $T.PSObject.Properties['durationMs'] -and $null -ne $T.durationMs) { $dur = [double]$T.durationMs / 1000.0 } } catch { $dur = 0.0 }
    if ($dur -lt 0) { $dur = 0.0 }
    $unavailable = $false
    try { if ($null -ne $T.PSObject.Properties['available'] -and $T.available -eq $false) { $unavailable = $true } } catch { }
    $titleClean = $title
    try { $c = Clean-CoverQueryText $title; if ($c) { $titleClean = $c } } catch { }
    $trackId = $id
    if ($albumId -match '^[0-9]+$') { $trackId = $id + ':' + $albumId }
    return [pscustomobject]@{
        Id = $id; TrackId = $trackId; Name = $name; Artist = $artist; Title = $titleClean; Album = $albumsTitle
        Duration = $dur; ThumbUrl = (Get-YandexCoverUrl $cover); Unavailable = $unavailable
    }
}

function ConvertFrom-YandexSearchResponse {
    # Разбирает ответ /search?type=track в список треков вкладки Яндекс Музыка.
    param($Data, [int]$MaxItems = 20)
    $res = [System.Collections.Generic.List[object]]::new()
    if ($null -eq $Data) { return ,$res }
    $items = $null
    try {
        if ($null -ne $Data.PSObject.Properties['result'] -and $null -ne $Data.result -and $null -ne $Data.result.PSObject.Properties['tracks'] -and $null -ne $Data.result.tracks -and $null -ne $Data.result.tracks.PSObject.Properties['results']) { $items = $Data.result.tracks.results }
    } catch { $items = $null }
    if ($null -eq $items) { return ,$res }
    $seen = @{}
    foreach ($t in @($items)) {
        if ($res.Count -ge $MaxItems) { break }
        $tr = ConvertTo-YandexTrack $t
        if ($null -eq $tr) { continue }
        if ($seen.ContainsKey($tr.Id)) { continue }
        $seen[$tr.Id] = $true
        $res.Add($tr)
    }
    return ,$res
}

function Get-YandexSearchList {
    # Поиск треков: GET /search?text=...&type=track&page=0 (работает и без токена — тогда только превью).
    param([string]$Query, [int]$Limit = 20)
    $res = [System.Collections.Generic.List[object]]::new()
    $q = ([string]$Query).Trim()
    if (-not $q) { return ,$res }
    $path = '/search?text=' + [Uri]::EscapeDataString($q) + '&type=track&page=0&nocorrect=false'
    $data = Invoke-YandexApi -Path $path
    $parsed = ConvertFrom-YandexSearchResponse -Data $data -MaxItems $Limit
    return ,$parsed
}

# ============================== Яндекс Музыка: свои плейлисты ==============================

function Get-YandexUid {
    # UID текущего пользователя Яндекс Музыки (из /account/status), кэшируется.
    if ([string]$script:YandexUid) { return [string]$script:YandexUid }
    if (-not (Get-YandexToken)) { return '' }
    $data = Invoke-YandexApi -Path '/account/status' -RequireAuth
    $uid = ''
    try {
        if ($null -ne $data -and $null -ne $data.result -and $null -ne $data.result.account -and $null -ne $data.result.account.uid) { $uid = [string]$data.result.account.uid }
    } catch { $uid = '' }
    if ($uid) { $script:YandexUid = $uid }
    return $uid
}

function Invoke-YandexTracksByIds {
    # Пакетное получение полных данных треков: POST /tracks (track-ids = JSON-массив id). Возвращает @{ id = track }.
    param([string[]]$TrackIds, [int]$TimeoutMs = 15000)
    $out = @{}
    $ids = @($TrackIds | Where-Object { $_ } | Select-Object -Unique)
    if ($ids.Count -eq 0) { return $out }
    $tok = ''
    try { $tok = Get-YandexToken } catch { $tok = '' }
    if (-not $tok) { return $out }
    $base = ''
    try { $base = [string]$script:YandexApiBase } catch { }
    if (-not $base) { $base = 'https://api.music.yandex.net' }
    $url = $base.TrimEnd('/') + '/tracks'
    $body = 'track-ids=' + [Uri]::EscapeDataString((ConvertTo-Json -InputObject @($ids) -Compress)) + '&with-positions=true'
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    $text = ''
    $attempt = 0
    $refreshed = $false
    while ($attempt -lt 2) {
        $attempt++
        $hc = 0
        try {
            $req = [System.Net.HttpWebRequest]::Create($url)
            $req.Method = 'POST'
            $req.Timeout = $TimeoutMs
            $req.ReadWriteTimeout = $TimeoutMs
            $req.UserAgent = 'Yandex-Music-API'
            $req.Accept = 'application/json'
            $req.ContentType = 'application/x-www-form-urlencoded'
            try { $req.Headers['X-Yandex-Music-Client'] = 'WindowsPhone/3.20.1' } catch { }
            try { $req.Headers['Authorization'] = 'OAuth ' + $tok } catch { }
            $bytes = [Text.Encoding]::UTF8.GetBytes($body)
            $req.ContentLength = $bytes.Length
            $rs = $req.GetRequestStream()
            try { $rs.Write($bytes, 0, $bytes.Length) } finally { $rs.Close() }
            $resp = $req.GetResponse()
            try {
                $hc = [int]$resp.StatusCode
                $sr = New-Object System.IO.StreamReader($resp.GetResponseStream(), [Text.Encoding]::UTF8)
                try { $text = $sr.ReadToEnd() } finally { $sr.Close() }
            } finally { $resp.Close() }
        } catch [System.Net.WebException] {
            $we = $_.Exception
            if ($we.Response) { try { $hc = [int]$we.Response.StatusCode; $we.Response.Close() } catch { } }
            $text = ''
        } catch { $text = ''; break }
        if ($hc -eq 401 -and -not $refreshed -and (Get-YandexRefreshToken)) {
            $refreshed = $true
            if (Invoke-YandexTokenRefresh) { try { $tok = Get-YandexToken } catch { }; $attempt = 0; continue }
        }
        if ($text) { break }
    }
    if (-not $text) { return $out }
    $data = $null
    try { $data = $text | ConvertFrom-Json } catch { return $out }
    $arr = @()
    try { if ($null -ne $data -and $null -ne $data.result) { $arr = @($data.result) } } catch { $arr = @() }
    foreach ($t in $arr) {
        $c = ConvertTo-YandexTrack $t
        if ($null -ne $c -and [string]$c.Id) { $out[[string]$c.Id] = $c }
    }
    return $out
}

function ConvertFrom-YandexPlaylistTracks {
    # Превращает tracks из ответа /users/{uid}/playlists/{kind} в список треков плеера.
    # Полные объекты берутся сразу; «короткие» ссылки (только id/albumId) догружаются пакетно через POST /tracks.
    param($Playlist)
    $out = [System.Collections.Generic.List[object]]::new()
    if ($null -eq $Playlist) { return ,$out }
    $entries = @()
    try { if ($null -ne $Playlist.PSObject.Properties['tracks'] -and $null -ne $Playlist.tracks) { $entries = @($Playlist.tracks) } } catch { $entries = @() }
    $slots = New-Object object[] $entries.Count
    $pending = [System.Collections.Generic.List[object]]::new()
    for ($i = 0; $i -lt $entries.Count; $i++) {
        $e = $entries[$i]
        if ($null -eq $e) { continue }
        $trobj = $null
        try { if ($null -ne $e.PSObject.Properties['track'] -and $null -ne $e.track) { $trobj = $e.track } } catch { $trobj = $null }
        if ($null -eq $trobj) {
            try { if ($null -ne $e.PSObject.Properties['title'] -and $e.title) { $trobj = $e } } catch { }
        }
        $alb = ''
        try { if ($null -ne $e.PSObject.Properties['albumId'] -and $e.albumId) { $alb = [string]$e.albumId } } catch { }
        if (-not $alb) { try { if ($null -ne $e.PSObject.Properties['album_id'] -and $e.album_id) { $alb = [string]$e.album_id } } catch { } }
        if ($null -ne $trobj) {
            $c = ConvertTo-YandexTrack $trobj
            if ($null -ne $c) {
                if ($alb -and ([string]$c.TrackId) -notmatch ':') { $c.TrackId = ([string]$c.Id + ':' + $alb) }
                $slots[$i] = $c
            }
            continue
        }
        # короткая ссылка: только id / albumId
        $tid = ''
        try { if ($null -ne $e.PSObject.Properties['id'] -and $null -ne $e.id) { $tid = [string]$e.id } } catch { $tid = '' }
        if ($tid -notmatch '^[0-9]+(:[0-9]+)?$') {
            $mm = [regex]::Match($tid, '^([0-9]+):')
            if ($mm.Success) { $tid = $mm.Groups[1].Value } else { $tid = '' }
        }
        if ($tid -match '^([0-9]+)') {
            $tidNum = $Matches[1]
            $fullId = $tidNum
            if ($alb -match '^[0-9]+$') { $fullId = $tidNum + ':' + $alb }
            $pending.Add(@{ Index = $i; Id = $tidNum; TrackId = $fullId })
        }
    }
    if ($pending.Count -gt 0) {
        $i = 0
        while ($i -lt $pending.Count) {
            $end = [Math]::Min($i + 50, $pending.Count)
            $chunk = @()
            for ($k = $i; $k -lt $end; $k++) { $chunk += [string]$pending[$k].TrackId }
            $map = @{}
            try { $map = Invoke-YandexTracksByIds -TrackIds $chunk } catch { $map = @{} }
            for ($k = $i; $k -lt $end; $k++) {
                $pe = $pending[$k]
                $tidVal = [string]$pe.Id
                if ($map.ContainsKey($tidVal)) { $slots[[int]$pe.Index] = $map[$tidVal] }
                else {
                    # запасной вариант: без названия, но с корректным id (плеер догрузит его при воспроизведении)
                    $slots[[int]$pe.Index] = [pscustomobject]@{ Id = $tidVal; TrackId = [string]$pe.TrackId; Name = ('Трек ' + $tidVal); Artist = ''; Title = ''; Album = ''; Duration = 0.0; ThumbUrl = ''; Unavailable = $false }
                }
            }
            $i = $end
        }
    }
    foreach ($s in $slots) { if ($null -ne $s) { $out.Add($s) } }
    return ,$out
}

function Get-YandexPlaylists {
    # Список своих плейлистов Яндекс Музыки: GET /users/{uid}/playlists/list.
    $uid = Get-YandexUid
    if (-not $uid) { throw 'не удалось определить пользователя Яндекса (проверьте токен).' }
    $data = Invoke-YandexApi -Path ('/users/' + [Uri]::EscapeDataString($uid) + '/playlists/list') -RequireAuth
    $res = [System.Collections.Generic.List[object]]::new()
    $items = @()
    try { if ($null -ne $data -and $null -ne $data.result) { $items = @($data.result) } } catch { $items = @() }
    foreach ($pl in $items) {
        if ($null -eq $pl) { continue }
        $kind = ''
        try { if ($null -ne $pl.PSObject.Properties['kind'] -and $null -ne $pl.kind) { $kind = [string]$pl.kind } } catch { $kind = '' }
        if (-not $kind) { continue }
        $title = ''
        try { if ($null -ne $pl.PSObject.Properties['title'] -and $pl.title) { $title = (([string]$pl.title) -replace '[\x00-\x1F]', ' ' -replace '\s+', ' ').Trim() } } catch { }
        if (-not $title) { $title = 'Плейлист ' + $kind }
        $cnt = 0
        try { if ($null -ne $pl.PSObject.Properties['trackCount'] -and $null -ne $pl.trackCount) { $cnt = [int]$pl.trackCount } } catch { $cnt = 0 }
        if ($cnt -le 0) { try { if ($null -ne $pl.PSObject.Properties['track_count'] -and $null -ne $pl.track_count) { $cnt = [int]$pl.track_count } } catch { $cnt = 0 } }
        $puid = $uid
        try { if ($null -ne $pl.PSObject.Properties['uid'] -and $null -ne $pl.uid) { $puid = [string]$pl.uid } } catch { }
        $res.Add([pscustomobject]@{ Kind = $kind; Uid = $puid; Title = $title; Count = $cnt })
    }
    return ,$res
}

function Load-YandexPlaylists {
    param([switch]$Force)
    if ($script:YandexPlaylistsLoading) { return }
    $script:YandexPlaylistsError = ''
    if (-not (Get-YandexToken)) {
        $script:YandexPlaylistsError = 'Нужен токен Яндекс Музыки: нажмите K и вставьте токен (или введите "код").'
        $script:YandexPlaylists = [System.Collections.Generic.List[object]]::new()
        $script:YandexPlaylistsLoaded = $false
        return
    }
    if ($script:YandexPlaylistsLoaded -and -not $Force) { return }
    $script:YandexPlaylistsLoading = $true
    $script:RedrawRequested = $true
    try {
        $script:YandexPlaylists = Get-YandexPlaylists
        $script:YandexPlaylistsLoaded = $true
    } catch {
        $script:YandexPlaylistsLoaded = $false
        $script:YandexPlaylists = [System.Collections.Generic.List[object]]::new()
        $em = [string]$_.Exception.Message
        if ($em -notmatch '^Яндекс') { $em = 'Яндекс Музыка: ' + $em }
        $script:YandexPlaylistsError = $em
    } finally {
        $script:YandexPlaylistsLoading = $false
        $script:RedrawRequested = $true
    }
}

function Get-YandexPlaylistTracks {
    param($Playlist)
    if ($null -eq $Playlist) { throw 'плейлист не выбран' }
    $uid = [string]$Playlist.Uid
    if (-not $uid) { $uid = Get-YandexUid }
    if (-not $uid) { throw 'не удалось определить пользователя Яндекса.' }
    $kind = [string]$Playlist.Kind
    if (-not $kind) { throw 'некорректный идентификатор плейлиста.' }
    $path = '/users/' + [Uri]::EscapeDataString($uid) + '/playlists/' + [Uri]::EscapeDataString($kind)
    $data = Invoke-YandexApi -Path $path -RequireAuth
    $pl = $null
    try { $pl = $data.result } catch { $pl = $null }
    if ($null -eq $pl) { throw 'плейлист не найден.' }
    return (ConvertFrom-YandexPlaylistTracks -Playlist $pl)
}

function Get-YandexLikedTracks {
    # Треки с отметкой "Мне нравится": GET /users/{uid}/likes/tracks -> result.library.tracks (полные или короткие ссылки).
    $uid = Get-YandexUid
    if (-not $uid) { throw 'не удалось определить пользователя Яндекса (проверьте токен).' }
    $data = Invoke-YandexApi -Path ('/users/' + [Uri]::EscapeDataString($uid) + '/likes/tracks') -RequireAuth
    $lib = $null
    try { if ($null -ne $data -and $null -ne $data.result -and $null -ne $data.result.PSObject.Properties['library'] -and $null -ne $data.result.library) { $lib = $data.result.library } } catch { }
    if ($null -eq $lib) {
        try { if ($null -ne $data -and $null -ne $data.result -and $null -ne $data.result.PSObject.Properties['tracks']) { $lib = $data.result } } catch { }
    }
    $empty = [System.Collections.Generic.List[object]]::new()
    if ($null -eq $lib) { return ,$empty }
    $tracksArr = @()
    try { if ($null -ne $lib.PSObject.Properties['tracks'] -and $null -ne $lib.tracks) { $tracksArr = @($lib.tracks) } } catch { $tracksArr = @() }
    if ($tracksArr.Count -eq 0) { return ,$empty }
    $wrap = [pscustomobject]@{ tracks = $tracksArr }
    $list = ConvertFrom-YandexPlaylistTracks -Playlist $wrap
    if ($null -eq $list) { return ,$empty }
    return ,$list
}

function Enter-YandexTab {
    # При входе на вкладку Яндекс Музыка показываем лайкнутые треки ("Мне нравится"), если нет поиска/волны/плейлиста.
    try {
        if (-not (Get-YandexToken)) { return }
        if ($script:YandexWaveActive) { return }
        if ($script:YandexQuery) { return }
        if ($null -ne $script:YandexPlaylistActive) { return }
        if ($script:YandexLikesLoaded) { return }
        $liked = Get-YandexLikedTracks
        if ($null -ne $liked -and $liked.Count -gt 0) {
            $script:YandexLikesLoaded = $true
            $script:YandexLikedList = $liked
            $script:YandexSearchList = $liked
            $script:YandexSearched = $false
            $script:YandexError = ''
            Set-YandexDisplayedList $liked
            if ($script:Tab -eq 'yandex') { Set-Cursor 0; Set-ListTop 0 }
            $script:RedrawRequested = $true
        }
    } catch { }
}

function Set-YandexDisplayedList {
    # Заменяет отображаемый список Яндекс Музыки (поиск / плейлист), сохраняя привязку к играющему треку.
    param($NewList)
    if ($null -eq $NewList) { $NewList = [System.Collections.Generic.List[object]]::new() }
    $key = ''
    if ($script:CurrentSource -eq 'yandex' -and -not $script:YandexWaveActive) {
        try { $key = [string]$script:YandexPlayingKey } catch { $key = '' }
        if (-not $key -and $null -ne $script:Yandex -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Yandex.Count) { $key = [string]$script:Yandex[$script:CurrentIndex].Id }
    }
    $script:Yandex = $NewList
    $cnt = $NewList.Count
    if ($script:CurrentSource -eq 'yandex' -and -not $script:YandexWaveActive) {
        $found = -1
        if ($key) {
            for ($i = 0; $i -lt $cnt; $i++) { if ([string]$NewList[$i].Id -eq $key) { $found = $i; break } }
        } elseif ($script:CurrentIndex -lt $cnt) { $found = $script:CurrentIndex }
        $script:CurrentIndex = $found
    }
    if ($script:Tab -eq 'yandex') {
        if ($cnt -le 0) { Set-Cursor 0 }
        elseif ($script:CursorIndex -lt 0 -or $script:CursorIndex -ge $cnt) { Set-Cursor ($cnt - 1) }
    }
    if ($script:YandexCursor -lt 0) { $script:YandexCursor = 0 }
    if ($script:YandexCursor -ge $cnt) { $script:YandexCursor = [Math]::Max(0, $cnt - 1) }
}

function Load-YandexPlaylistTracks {
    # Загружает выбранный плейлист Яндекс Музыки и показывает его треки в списке вкладки.
    param($Playlist)
    if ($null -eq $Playlist) { return $false }
    if (-not (Get-YandexToken)) { Set-Message 'Нужен токен Яндекс Музыки (нажмите K).' -DurationSeconds 4; return $false }
    $title = [string]$Playlist.Title
    if (-not $title) { $title = 'плейлист' }
    $script:YandexPlaylistLoading = $true
    Set-Message ('Яндекс Музыка: загрузка плейлиста "' + $title + '"...') -DurationSeconds 15
    Show-DashboardNow
    try {
        $list = Get-YandexPlaylistTracks -Playlist $Playlist
        if ($script:YandexWaveActive) { Stop-YandexWaveState }
        $script:YandexPlaylistActive = $Playlist
        $script:YandexPlaylistTracks = $list
        Set-YandexDisplayedList $list
        if ($script:Tab -eq 'yandex') { Set-Cursor 0; Set-ListTop 0 }
        $n = $list.Count
        if ($n -eq 0) { Set-Message ('Яндекс Музыка: плейлист "' + $title + '" пуст.') -DurationSeconds 4 }
        else { Set-Message ('Яндекс Музыка: плейлист "' + $title + '" - треков: ' + $n + '.') -DurationSeconds 4 }
        return $true
    } catch {
        $em = [string]$_.Exception.Message
        if ($em -notmatch '^Яндекс') { $em = 'Яндекс Музыка: ' + $em }
        Set-Message $em -DurationSeconds 8 -IsError
        return $false
    } finally {
        $script:YandexPlaylistLoading = $false
        $script:RedrawRequested = $true
    }
}

function Show-YandexMainList {
    # Возвращает вкладку Яндекс Музыки к основному списку (результаты поиска).
    $searchList = $script:YandexSearchList
    if ($null -eq $searchList) { $searchList = [System.Collections.Generic.List[object]]::new() }
    $script:YandexPlaylistActive = $null
    $script:YandexPlaylistTracks = $null
    Set-YandexDisplayedList $searchList
    if ($script:Tab -eq 'yandex') { Set-Cursor 0; Set-ListTop 0 }
    if ($script:YandexQuery) { Set-Message ('Яндекс Музыка: результаты поиска "' + $script:YandexQuery + '" - треков: ' + $searchList.Count + '.') -DurationSeconds 3 }
    else { Set-Message ('Яндекс Музыка: основной список - треков: ' + $searchList.Count + '.') -DurationSeconds 3 }
    $script:RedrawRequested = $true
}
function Clear-YandexCacheOld {
    $dir = ''
    try { $dir = [string]$script:YandexCacheDir } catch { }
    if (-not $dir) { $dir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioYandexCache' }
    if (-not (Test-Path -LiteralPath $dir)) { return }
    try {
        Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue | Where-Object { ((Get-Date) - $_.LastWriteTime).TotalHours -ge 24 -or ($_.Extension -eq '.part' -and ((Get-Date) - $_.LastWriteTime).TotalMinutes -ge 30) } | Remove-Item -Force -ErrorAction SilentlyContinue
    } catch { }
}

function Clear-YandexCacheAll {
    $dir = ''
    try { $dir = [string]$script:YandexCacheDir } catch { }
    if (-not $dir) { $dir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioYandexCache' }
    if (-not (Test-Path -LiteralPath $dir)) { return }
    try { Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue } catch { }
}

function Get-YandexDownloadEntry {
    # Выбирает лучший вариант из /tracks/{id}/download-info: полный mp3 (не preview) с максимальным битрейтом, иначе preview.
    param([string]$TrackId)
    if ($TrackId -notmatch '^[0-9]+(:[0-9]+)?$') { throw 'некорректный идентификатор трека Яндекс Музыки' }
    $data = Invoke-YandexApi -Path ('/tracks/' + $TrackId + '/download-info')
    $list = $null
    try { if ($null -ne $data.PSObject.Properties['result']) { $list = $data.result } } catch { $list = $null }
    if ($null -eq $list -or @($list).Count -eq 0) { throw 'нет доступных аудиоформатов у трека.' }
    $best = $null; $bestScore = -1.0
    foreach ($e in @($list)) {
        if ($null -eq $e) { continue }
        $u = ''
        try { if ($null -ne $e.PSObject.Properties['downloadInfoUrl'] -and $e.downloadInfoUrl) { $u = [string]$e.downloadInfoUrl } } catch { }
        if (-not $u) { continue }
        $codec = ''
        try { if ($null -ne $e.PSObject.Properties['codec'] -and $e.codec) { $codec = ([string]$e.codec).ToLowerInvariant() } } catch { }
        $preview = $false
        try { if ($null -ne $e.PSObject.Properties['preview'] -and $e.preview -eq $true) { $preview = $true } } catch { }
        $br = 0.0
        try { if ($null -ne $e.PSObject.Properties['bitrate'] -and $null -ne $e.bitrate) { $br = [double]$e.bitrate } } catch { $br = 0.0 }
        $score = 0.0
        if ($codec -eq 'mp3') { $score += 1000.0 } elseif ($codec -eq 'aac' -or $codec -eq 'm4a') { $score += 500.0 } else { $score += 100.0 }
        if (-not $preview) { $score += 1000000.0 }
        $score += $br
        if ($score -gt $bestScore) { $bestScore = $score; $best = @{ Url = $u; Codec = $codec; Preview = $preview; Bitrate = $br } }
    }
    if ($null -eq $best) { throw 'нет доступных аудиоформатов у трека.' }
    return $best
}

function Get-YandexDirectUrl {
    # Превращает downloadInfoUrl (XML с host/path/ts/s) в прямую ссылку на аудио.
    param([string]$DownloadInfoUrl)
    $xml = ''
    try {
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
        $req = [System.Net.HttpWebRequest]::Create($DownloadInfoUrl)
        $req.Method = 'GET'
        $req.Timeout = 15000
        $req.ReadWriteTimeout = 15000
        $req.UserAgent = 'Yandex-Music-API'
        try { $req.Headers['X-Yandex-Music-Client'] = 'WindowsPhone/3.20.1' } catch { }
        $tok = ''; try { $tok = Get-YandexToken } catch { $tok = '' }
        if ($tok) { try { $req.Headers['Authorization'] = 'OAuth ' + $tok } catch { } }
        $resp = $req.GetResponse()
        try {
            $sr = New-Object System.IO.StreamReader($resp.GetResponseStream(), [Text.Encoding]::UTF8)
            try { $xml = $sr.ReadToEnd() } finally { $sr.Close() }
        } finally { $resp.Close() }
    } catch [System.Net.WebException] {
        $we = $_.Exception
        $hc = 0; try { if ($we.Response) { $hc = [int]$we.Response.StatusCode } } catch { $hc = 0 }
        if ($hc -eq 401 -or $hc -eq 403) { throw 'токен Яндекс Музыки недействителен или истёк.' }
        if ($hc -eq 404) { throw 'трек недоступен для воспроизведения.' }
        if ($we.Status -eq [System.Net.WebExceptionStatus]::Timeout) { throw 'Яндекс Музыка не отвечает (превышено время ожидания).' }
        throw 'нет связи с Яндекс Музыкой (проверьте интернет).'
    } catch {
        if ($_.Exception -is [System.IO.IOException]) { throw 'нет связи с Яндекс Музыкой (проверьте интернет).' }
        throw
    }
    if (-not $xml) { throw 'Яндекс Музыка вернула пустую ссылку на аудио.' }
    $h = ([regex]::Match($xml, '<host>([^<]+)</host>')).Groups[1].Value
    $pth = ([regex]::Match($xml, '<path>([^<]+)</path>')).Groups[1].Value
    $ts = ([regex]::Match($xml, '<ts>([^<]+)</ts>')).Groups[1].Value
    $s = ([regex]::Match($xml, '<s>([^<]+)</s>')).Groups[1].Value
    if (-not $h -or -not $pth -or -not $ts -or -not $s) { throw 'не удалось разобрать ссылку на аудио Яндекс Музыки.' }
    $scheme = 'https'
    if ($h -match '^(127\.0\.0\.1|localhost)(:\d+)?$') { $scheme = 'http' }
    return ($scheme + '://' + $h + '/get-mp3/' + $s + '/' + $ts + $pth)
}

function Update-YandexProgressDisplay {
    if ($script:UseUi) {
        # В режиме текста песни не трогаем нижнюю строку (там подсказка/сообщение экрана текста).
        if ($script:LyricsMode) { return }
        try {
            $si = Get-StatusInfo
            Write-Cell ($script:DrawH - 1) $si.Text $si.Color
        } catch { }
    }
}

function Save-YandexStreamToFile {
    # Скачивает mp3 по прямой ссылке в файл (ручная обработка редиректов 301/302/307/308 и прогресс в статусе).
    param([string]$Url, [string]$Path)
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    $dir = [IO.Path]::GetDirectoryName($Path)
    if ($dir -and -not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force -ErrorAction Stop) }
    $tmp = $Path + '.part'
    try { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } } catch { }
    $script:YandexPrepPercent = 0
    $cur = $Url
    $resp = $null
    try {
        for ($hop = 0; $hop -lt 6; $hop++) {
            $req = [System.Net.HttpWebRequest]::Create($cur)
            $req.Method = 'GET'
            $req.Timeout = 15000
            $req.ReadWriteTimeout = 20000
            $req.AllowAutoRedirect = $false
            $req.UserAgent = 'Yandex-Music-API'
            $req.Accept = '*/*'
            try { $req.Headers['X-Yandex-Music-Client'] = 'WindowsPhone/3.20.1' } catch { }
            try { $req.ServicePoint.Expect100Continue = $false } catch { }
            $resp = $null
            try { $resp = $req.GetResponse() }
            catch [System.Net.WebException] {
                $we = $_.Exception
                $sc = 0; $loc = ''
                if ($we.Response) {
                    try { $sc = [int]$we.Response.StatusCode } catch { $sc = 0 }
                    if ($sc -ge 300 -and $sc -lt 400) {
                        try { $loc = [string]$we.Response.Headers['Location'] } catch { $loc = '' }
                        try { $we.Response.Close() } catch { }
                        if (-not $loc) { throw 'редирект без адреса.' }
                        $cur = ([Uri]::new([Uri]$cur, $loc)).AbsoluteUri
                        continue
                    }
                }
                throw
            }
            $code = [int]$resp.StatusCode
            if ($code -ge 300 -and $code -lt 400) {
                $loc = ''
                try { $loc = [string]$resp.Headers['Location'] } catch { $loc = '' }
                try { $resp.Close() } catch { }
                $resp = $null
                if (-not $loc) { throw 'редирект без адреса.' }
                $cur = ([Uri]::new([Uri]$cur, $loc)).AbsoluteUri
                continue
            }
            break
        }
        if ($null -eq $resp) { throw 'слишком много перенаправлений.' }
        $total = [long]$resp.ContentLength
        $in = $resp.GetResponseStream()
        $fs = [IO.File]::Open($tmp, [IO.FileMode]::Create, [IO.FileAccess]::Write)
        $readTotal = [long]0; $lastPct = -1
        try {
            $buf = New-Object byte[] 131072
            while ($true) {
                $n = $in.Read($buf, 0, $buf.Length)
                if ($n -le 0) { break }
                $fs.Write($buf, 0, $n)
                $readTotal += $n
                if ($total -gt 0) {
                    $pct = [int][Math]::Floor(100.0 * $readTotal / $total)
                    if ($pct -gt 100) { $pct = 100 }
                    if ($pct -ne $lastPct) { $lastPct = $pct; $script:YandexPrepPercent = $pct; Update-YandexProgressDisplay }
                }
            }
        } finally { $fs.Close(); $in.Close(); $resp.Close(); $resp = $null }
        if ($readTotal -le 0) { throw 'Яндекс Музыка вернула пустой аудиофайл.' }
        try { if (Test-Path -LiteralPath $Path) { Remove-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue } } catch { }
        Move-Item -LiteralPath $tmp -Destination $Path -Force
        $script:YandexPrepPercent = 100
        return $Path
    } catch {
        try { if ($resp) { $resp.Close() } } catch { }
        try { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } } catch { }
        $ex = $_.Exception
        while ($ex -and $ex -isnot [System.Net.WebException] -and $ex.InnerException) { $ex = $ex.InnerException }
        if ($ex -is [System.Net.WebException]) {
            $hc = 0; try { if ($ex.Response) { $hc = [int]$ex.Response.StatusCode } } catch { $hc = 0 }
            if ($hc -eq 401 -or $hc -eq 403) { throw 'токен Яндекс Музыки недействителен или истёк.' }
            if ($hc -eq 404 -or $hc -eq 410) { throw 'трек недоступен для воспроизведения.' }
            if ($hc -ge 400) { throw ('не удалось скачать трек (HTTP ' + $hc + ').') }
            if ($ex.Status -eq [System.Net.WebExceptionStatus]::Timeout) { throw 'Яндекс Музыка не отвечает (превышено время ожидания).' }
            throw 'нет связи с Яндекс Музыкой (проверьте интернет).'
        }
        throw
    }
}

function Get-YandexTrackFile {
    # Локальный mp3 трека в кэше (12 часов): download-info -> XML -> прямая ссылка -> скачивание.
    param($Track, [switch]$Force)
    if ($null -eq $Track) { throw 'трек не выбран' }
    $id = [string]$Track.Id
    if ($id -notmatch '^[0-9]+$') { throw 'некорректный идентификатор трека Яндекс Музыки' }
    $dir = ''
    try { $dir = [string]$script:YandexCacheDir } catch { }
    if (-not $dir) { $dir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioYandexCache' }
    if (-not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force -ErrorAction Stop) }
    $dest = Join-Path $dir ('ya_' + $id + '.mp3')
    if (-not $Force -and (Test-Path -LiteralPath $dest)) {
        try { $fi = Get-Item -LiteralPath $dest; if ($fi.Length -gt 0 -and ((Get-Date) - $fi.LastWriteTime).TotalHours -lt 12) { return $fi.FullName } } catch { }
    }
    $trackId = $id
    if ($null -ne $Track.PSObject.Properties['TrackId'] -and $Track.TrackId) { $trackId = [string]$Track.TrackId }
    $entry = Get-YandexDownloadEntry -TrackId $trackId
    $direct = Get-YandexDirectUrl -DownloadInfoUrl ([string]$entry.Url)
    return (Save-YandexStreamToFile -Url $direct -Path $dest)
}

function ConvertFrom-YandexWaveResponse {
    # Разбирает ответ rotor/station/.../tracks (sequence[].track) в список треков.
    param($Data)
    $res = [System.Collections.Generic.List[object]]::new()
    if ($null -eq $Data) { return ,$res }
    $seq = $null
    try { if ($null -ne $Data.PSObject.Properties['result'] -and $null -ne $Data.result -and $null -ne $Data.result.PSObject.Properties['sequence']) { $seq = $Data.result.sequence } } catch { $seq = $null }
    if ($null -eq $seq) { return ,$res }
    foreach ($it in @($seq)) {
        if ($null -eq $it) { continue }
        $tr = $it
        try { if ($null -ne $it.PSObject.Properties['track'] -and $null -ne $it.track) { $tr = $it.track } } catch { $tr = $it }
        $c = ConvertTo-YandexTrack $tr
        if ($null -ne $c) { $res.Add($c) }
    }
    return ,$res
}

function Invoke-YandexWavePost {
    # POST JSON к API Яндекс Музыки (настройки/фидбек волны). Ошибки не критичны: возвращает $true/$false.
    param([string]$Path, [string]$JsonBody, [int]$TimeoutMs = 3000)
    $tok = ''
    try { $tok = Get-YandexToken } catch { $tok = '' }
    if (-not $tok) { return $false }
    $base = ''
    try { $base = [string]$script:YandexApiBase } catch { }
    if (-not $base) { $base = 'https://api.music.yandex.net' }
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    try {
        $req = [System.Net.HttpWebRequest]::Create($base.TrimEnd('/') + $Path)
        $req.Method = 'POST'
        $req.Timeout = $TimeoutMs
        $req.ReadWriteTimeout = $TimeoutMs
        $req.UserAgent = 'Yandex-Music-API'
        $req.Accept = 'application/json'
        $req.ContentType = 'application/json; charset=utf-8'
        try { $req.Headers['X-Yandex-Music-Client'] = 'WindowsPhone/3.20.1' } catch { }
        try { $req.Headers['Authorization'] = 'OAuth ' + $tok } catch { }
        $bytes = [Text.Encoding]::UTF8.GetBytes([string]$JsonBody)
        $req.ContentLength = $bytes.Length
        $rs = $req.GetRequestStream()
        try { $rs.Write($bytes, 0, $bytes.Length) } finally { $rs.Close() }
        $resp = $req.GetResponse()
        try { $code = [int]$resp.StatusCode } finally { $resp.Close() }
        return ($code -ge 200 -and $code -lt 300)
    } catch { return $false }
}

function Set-YandexWaveVariety {
    # Меняет настройки станции «Моя волна» (настроение и разнообразие) перед новой волной/порцией,
    # чтобы даже на одном токене волна каждый раз была другой. Ошибки игнорируются.
    if (-not (Get-YandexToken)) { return $false }
    $moods = @('all', 'active', 'fun', 'calm', 'sad')
    $divs = @('default', 'discover', 'popular', 'favorite')
    $prevM = ''; $prevD = ''
    try { $prevM = [string]$script:YandexWaveMood; $prevD = [string]$script:YandexWaveDiversity } catch { }
    $m = $moods[(Get-Random -Minimum 0 -Maximum $moods.Count)]
    $d = $divs[(Get-Random -Minimum 0 -Maximum $divs.Count)]
    $tries = 0
    while ($m -eq $prevM -and $d -eq $prevD -and $tries -lt 10) {
        $m = $moods[(Get-Random -Minimum 0 -Maximum $moods.Count)]
        $d = $divs[(Get-Random -Minimum 0 -Maximum $divs.Count)]
        $tries++
    }
    $body = (@{ moodEnergy = $m; diversity = $d; type = 'rotor'; language = 'any' } | ConvertTo-Json -Compress)
    $ok = $false
    try { $ok = [bool](Invoke-YandexWavePost -Path '/rotor/station/user:onyourwave/settings3' -JsonBody $body) } catch { $ok = $false }
    if ($ok) {
        $script:YandexWaveMood = $m
        $script:YandexWaveDiversity = $d
    }
    return $ok
}

function Send-YandexWaveFeedback {
    # Фидбек ротору о треке (trackStarted / trackFinished / skip): без него Яндекс считает, что волна не играет,
    # и выдаёт те же треки; с ним цепочка продолжается и волна меняется.
    param([string]$Type, [string]$TrackId = '', [double]$TotalPlayedSeconds = 0)
    if (-not $Type) { return $false }
    if (-not (Get-YandexToken)) { return $false }
    if (-not $TrackId) { try { $TrackId = [string]$script:YandexWaveLastTrackId } catch { $TrackId = '' } }
    $obj = @{ type = $Type; timestamp = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ss.fffZ') }
    if ($TrackId) { $obj.trackId = $TrackId }
    if ($TotalPlayedSeconds -gt 0) { $obj.totalPlayedSeconds = [Math]::Round($TotalPlayedSeconds, 1) }
    $path = '/rotor/station/user:onyourwave/feedback'
    $bid = ''
    try { $bid = [string]$script:YandexWaveBatchId } catch { $bid = '' }
    if ($bid) { $path += '?batch-id=' + [Uri]::EscapeDataString($bid) }
    $body = ($obj | ConvertTo-Json -Compress)
    try { return [bool](Invoke-YandexWavePost -Path $path -JsonBody $body -TimeoutMs 2500) } catch { return $false }
}

function Get-YandexWaveBatch {
    # Очередная порция «Моей волны» (rotor, станция user:onyourwave); нужен токен.
    # queue=<id последнего трека> продолжает цепочку, поэтому следующие порции отличаются от первых.
    param([switch]$NoQueue)
    $tok = Get-YandexToken
    if (-not $tok) { throw 'нужен токен Яндекс Музыки (нажмите K и вставьте токен, см. YANDEX-README.txt).' }
    $path = '/rotor/station/user:onyourwave/tracks?settings2=true'
    $qid = ''
    if (-not $NoQueue) { try { $qid = ([string]$script:YandexWaveLastTrackId).Trim() } catch { $qid = '' } }
    if ($qid) { $path += '&queue=' + [Uri]::EscapeDataString($qid) }
    $data = Invoke-YandexApi -Path $path -RequireAuth
    $script:YandexWaveBatchId = ''
    try {
        if ($null -ne $data -and $null -ne $data.PSObject.Properties['result'] -and $null -ne $data.result -and $null -ne $data.result.PSObject.Properties['batchId'] -and $data.result.batchId) { $script:YandexWaveBatchId = [string]$data.result.batchId }
    } catch { }
    $batch = ConvertFrom-YandexWaveResponse -Data $data
    if ($batch.Count -eq 0) { throw 'Моя волна не вернула треки (проверьте токен).' }
    return ,$batch
}

function Get-YandexActiveTrack {
    if ($script:CurrentSource -ne 'yandex') { return $null }
    if ($script:YandexWaveActive) { return $script:YandexWaveTrack }
    if ($null -eq $script:Yandex) { return $null }
    if ($script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Yandex.Count) { return $script:Yandex[$script:CurrentIndex] }
    return $null
}

function Stop-YandexWaveState {
    $script:YandexWaveActive = $false
    $script:YandexWaveTrack = $null
    $script:YandexWaveQueue = [System.Collections.Generic.List[object]]::new()
    $script:YandexWavePos = 0
    $script:YandexWaveFailStreak = 0
    $script:YandexWaveSkipAt = $null
    $script:YandexWaveHold = $false
    $script:YandexWaveRetryAt = $null
    $script:YandexWaveRetryCount = 0
}

function Get-YandexWaveRecentFile {
    # Файл недавно игравших треков волны (отдельный для каждого токена), чтобы новая волна не повторялась.
    $dir = ''
    try { $dir = [string]$script:YandexCacheDir } catch { }
    if (-not $dir) { $dir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioYandexCache' }
    $tok = ''
    try { $tok = Get-YandexToken } catch { $tok = '' }
    $h = 'notoken'
    if ($tok) {
        try {
            $sha = [System.Security.Cryptography.SHA1]::Create()
            try { $hb = $sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($tok)) } finally { $sha.Dispose() }
            $h = ([BitConverter]::ToString($hb) -replace '-', '').ToLowerInvariant()
            if ($h.Length -gt 12) { $h = $h.Substring(0, 12) }
        } catch { $h = 'token' }
    }
    return (Join-Path $dir ('wave_recent_' + $h + '.txt'))
}

function Initialize-YandexWaveSeen {
    # Подгружает с диска список недавно игравших треков волны для текущего токена.
    if ($null -eq $script:YandexWaveSeen) { $script:YandexWaveSeen = @{} }
    if ($null -eq $script:YandexWaveRecent) { $script:YandexWaveRecent = New-Object System.Collections.Generic.List[string] }
    $key = ''
    try { $key = Get-YandexWaveRecentFile } catch { $key = '' }
    if (-not $key) { return }
    if ([string]$script:YandexWaveSeenKey -eq $key) { return }
    $script:YandexWaveSeenKey = $key
    $script:YandexWaveSeen = @{}
    $script:YandexWaveRecent = New-Object System.Collections.Generic.List[string]
    try {
        if (Test-Path -LiteralPath $key -PathType Leaf) {
            $lines = [IO.File]::ReadAllLines($key, [Text.Encoding]::UTF8)
            foreach ($ln in $lines) {
                $id = ([string]$ln).Trim()
                if ($id -and $id -notmatch '\s' -and -not $script:YandexWaveSeen.ContainsKey($id)) {
                    $script:YandexWaveSeen[$id] = $true
                    $script:YandexWaveRecent.Add($id)
                }
            }
            while ($script:YandexWaveRecent.Count -gt 100) {
                $old = [string]$script:YandexWaveRecent[0]
                $script:YandexWaveRecent.RemoveAt(0)
                if ($script:YandexWaveSeen.ContainsKey($old)) { $script:YandexWaveSeen.Remove($old) }
            }
        }
    } catch { }
}

function Save-YandexWaveSeen {
    $key = ''
    try { $key = [string]$script:YandexWaveSeenKey } catch { $key = '' }
    if (-not $key) { return }
    try {
        $dir = [IO.Path]::GetDirectoryName($key)
        if ($dir -and -not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force -ErrorAction Stop) }
        $arr = @()
        if ($null -ne $script:YandexWaveRecent) { $arr = @($script:YandexWaveRecent.ToArray()) }
        [IO.File]::WriteAllLines($key, [string[]]$arr, (New-Object System.Text.UTF8Encoding($false)))
    } catch { }
}

function Add-YandexWaveRecentTrack {
    # Запоминает трек волны как недавно игравший (до 100 треков на токен), чтобы он не повторялся сразу.
    param([string]$Id)
    $Id = ([string]$Id).Trim()
    if (-not $Id) { return }
    if ($null -eq $script:YandexWaveSeen) { $script:YandexWaveSeen = @{} }
    if ($null -eq $script:YandexWaveRecent) { $script:YandexWaveRecent = New-Object System.Collections.Generic.List[string] }
    if (-not $script:YandexWaveSeen.ContainsKey($Id)) {
        $script:YandexWaveSeen[$Id] = $true
        $script:YandexWaveRecent.Add($Id)
    }
    while ($script:YandexWaveRecent.Count -gt 100) {
        $old = [string]$script:YandexWaveRecent[0]
        $script:YandexWaveRecent.RemoveAt(0)
        if ($script:YandexWaveSeen.ContainsKey($old)) { $script:YandexWaveSeen.Remove($old) }
    }
    Save-YandexWaveSeen
}

function Get-YandexWaveTracksForRefill {
    # Новая порция волны: убираем недавно игравшие треки, перемешиваем; если вся порция уже знакома -
    # меняем настройки станции и просим другую порцию (без queue). Так волна остаётся разной на одном токене.
    try { Initialize-YandexWaveSeen } catch { }
    if ($null -eq $script:YandexWaveSeen) { $script:YandexWaveSeen = @{} }
    $lastBatch = $null
    $triedVariety = $false
    for ($att = 1; $att -le 3; $att++) {
        $batch = $null
        if ($att -ge 2 -and -not $triedVariety) {
            $triedVariety = $true
            try { [void](Set-YandexWaveVariety) } catch { }
            $script:YandexWaveLastTrackId = ''
            $batch = Get-YandexWaveBatch -NoQueue
        } else {
            $batch = Get-YandexWaveBatch
        }
        if ($null -eq $batch -or $batch.Count -eq 0) { continue }
        $lastBatch = $batch
        $fresh = New-Object System.Collections.Generic.List[object]
        foreach ($t in $batch) {
            if ($null -eq $t) { continue }
            $tid = [string]$t.Id
            if (-not $script:YandexWaveSeen.ContainsKey($tid)) { $fresh.Add($t) }
        }
        if ($fresh.Count -gt 0) {
            for ($i = $fresh.Count - 1; $i -gt 0; $i--) {
                $j = Get-Random -Minimum 0 -Maximum ($i + 1)
                $tmp = $fresh[$i]; $fresh[$i] = $fresh[$j]; $fresh[$j] = $tmp
            }
            return ,$fresh
        }
    }
    # Все треки из выданных порций уже недавно играли - берём последнюю порцию как есть (в перемешанном порядке).
    if ($null -ne $lastBatch -and $lastBatch.Count -gt 0) {
        $any = New-Object System.Collections.Generic.List[object]
        foreach ($t in $lastBatch) { if ($null -ne $t) { $any.Add($t) } }
        for ($i = $any.Count - 1; $i -gt 0; $i--) {
            $j = Get-Random -Minimum 0 -Maximum ($i + 1)
            $tmp = $any[$i]; $any[$i] = $any[$j]; $any[$j] = $tmp
        }
        if ($any.Count -gt 0) { return ,$any }
    }
    throw 'Моя волна не вернула треки (проверьте токен).'
}

function Get-NextYandexWaveTrack {
    if ($script:YandexWavePos -ge $script:YandexWaveQueue.Count) {
        $batch = Get-YandexWaveTracksForRefill
        $script:YandexWaveQueue = $batch
        $script:YandexWavePos = 0
    }
    if ($script:YandexWaveQueue.Count -eq 0) { return $null }
    $t = $script:YandexWaveQueue[$script:YandexWavePos]
    $script:YandexWavePos++
    return $t
}

function Start-YandexWaveTrack {
    param($Track)
    if ($null -eq $Track) { return }
    $script:YandexWaveActive = $true
    $script:YandexWaveSkipAt = $null
    $script:YandexWaveHold = $false
    $script:YandexWaveRetryAt = $null
    $tid = ''
    try { if ($null -ne $Track.PSObject.Properties['Id'] -and $Track.Id) { $tid = [string]$Track.Id } } catch { $tid = '' }
    if ($tid) {
        $script:YandexWaveLastTrackId = $tid
        try { Add-YandexWaveRecentTrack $tid } catch { }
    }
    try { [void](Send-YandexWaveFeedback -Type 'trackStarted' -TrackId $tid) } catch { }
    Start-YandexTrackObject -Track $Track -Index -1 -Wave $true
}

function Next-YandexWaveTrack {
    $t = $null
    try { $t = Get-NextYandexWaveTrack } catch { $script:YandexWaveErr = $_.Exception.Message; return $false }
    if ($null -eq $t) { return $false }
    Start-YandexWaveTrack $t
    return $true
}

function Start-YandexWave {
    if (-not (Get-YandexToken)) {
        Set-Message 'Для «Моей волны» нужен токен Яндекс Музыки. Нажмите K и вставьте токен (YANDEX-README.txt).' -DurationSeconds 5
        return
    }
    Stop-YandexWaveState
    $script:YandexWaveActive = $true
    $script:YandexWaveErr = ''
    $script:InputBuffer = ''
    try { Initialize-YandexWaveSeen } catch { }
    # При каждом новом запуске волны - другие настройки станции (настроение/разнообразие), чтобы волна отличалась.
    try { [void](Set-YandexWaveVariety) } catch { }
    Show-DashboardNow
    $started = Next-YandexWaveTrack
    if (-not $started) {
        $script:YandexWaveActive = $false
        $why = 'нет треков'
        if ($script:YandexWaveErr) { $why = $script:YandexWaveErr }
        Set-Message ('Моя волна недоступна: ' + $why) -DurationSeconds 6 -IsError
        return
    }
    if ($script:State -ne 'failed') { Set-Message 'Моя волна: играет Яндекс Музыка.' -DurationSeconds 3 }
}

function Invoke-StartYandexWave {
    if ($script:Tab -ne 'yandex') { Switch-Tab 'yandex' }
    if (-not (Get-YandexToken)) {
        Set-Message 'Для «Моей волны» нужен токен Яндекс Музыки. Нажмите K и вставьте токен (YANDEX-README.txt).' -DurationSeconds 5
        return
    }
    Start-YandexWave
}

function Enter-YandexWaveHold {
    # «Моя волна» не выключается при сбое: ждём и пробуем снова (3, 6, 12, 24, 48, 60 с), пока не получится.
    param([string]$Why)
    if (-not $script:YandexWaveActive) { return }
    if (-not $Why) { $Why = 'нет связи' }
    $now = Get-Date
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    $script:YandexWaveHold = $true
    $script:YandexWaveSkipAt = $null
    $cnt = [int]$script:YandexWaveRetryCount + 1
    if ($cnt -lt 1) { $cnt = 1 }
    $script:YandexWaveRetryCount = $cnt
    $step = [Math]::Min(5, $cnt - 1)
    $delay = [int][Math]::Min(60, 3 * [Math]::Pow(2, $step))
    $script:YandexWaveRetryAt = $now.AddSeconds($delay)
    $script:YandexWaveErr = $Why
    $script:State = 'failed'
    $script:StateSince = $now
    $script:FailedReason = ('волна: ' + $Why)
    $script:ReconnectAttempts = 0
    $script:ReconnectAt = $null
    Set-Message ("Моя волна: $Why Повтор через $delay с (волна остаётся включённой).") -DurationSeconds ([Math]::Min(8, $delay + 2)) -IsError
}

function Handle-YandexFailure {
    param([string]$Reason)
    $now = Get-Date
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    $script:State = 'failed'
    $script:StateSince = $now
    $script:FailedReason = $Reason
    $script:ReconnectAttempts = 0
    $script:ReconnectAt = $null
    if (-not $script:MessageIsError) { $script:MessageUntil = [DateTime]::MinValue }
    if ($script:YandexWaveActive -and $script:CurrentSource -eq 'yandex') {
        $script:YandexWaveFailStreak++
        if ($script:YandexWaveFailStreak -lt 3) { $script:YandexWaveSkipAt = $now.AddMilliseconds(1500) }
        else {
            # Три неудачных трека подряд: волна не выключается, а ждёт и запрашивает следующую порцию.
            $script:YandexWaveSkipAt = $null
            $why = [string]$script:FailedReason
            if (-not $why) { $why = 'трек не загрузился' }
            Enter-YandexWaveHold $why
        }
    }
}

function Start-YandexTrackObject {
    param($Track, [int]$Index, [bool]$Wave = $false)
    if ($null -eq $Track) { return }
    $now = Get-Date
    $script:CurrentSource = 'yandex'
    if ($Wave) {
        $script:YandexWaveTrack = $Track
        $script:CurrentIndex = -1
    } else {
        $script:CurrentIndex = $Index
        $script:YandexCursor = $Index
        if ($script:Tab -eq 'yandex') { $script:CursorIndex = $Index }
    }
    if ($Wave) { $script:YandexPlayingKey = '' } else { $script:YandexPlayingKey = [string]$Track.Id }
    $script:InputBuffer = ''
    $script:ReconnectAttempts = 0
    $script:ReconnectAt = $null
    $script:FailedReason = ''
    $script:State = 'starting'
    $script:StateSince = $now
    $script:LastPos = -1.0
    $script:LastPosChange = $now
    $script:PlayStartedAt = $now
    $script:MusicTagLabel = ''
    $script:TrackDuration = 0.0
    if ($script:LyricsMode) { $script:LyricsNeedClear = $true }
    if ($null -ne $Track.PSObject.Properties['Duration'] -and $Track.Duration -gt 0) { $script:TrackDuration = [double]$Track.Duration }
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    $script:Message = ''
    $script:MessageUntil = [DateTime]::MinValue
    $script:YandexPreparing = $true
    $script:YandexPrepPercent = 0
    $script:YandexPrepName = [string]$Track.Name
    $script:RedrawRequested = $true
    Show-DashboardNow
    $playTarget = ''
    try {
        $playTarget = Get-YandexTrackFile -Track $Track
    } catch {
        $script:YandexPreparing = $false
        $script:YandexPrepName = ''
        $script:YandexPrepPercent = 0
        Handle-YandexFailure 'не удалось загрузить трек'
        $dm = [string]$_.Exception.Message
        if ($dm -notmatch '^Яндекс') { $dm = 'Яндекс Музыка: ' + $dm }
        Set-Message $dm -DurationSeconds 8 -IsError
        return
    }
    $script:YandexPreparing = $false
    $script:YandexPrepName = ''
    $script:YandexPrepPercent = 0
    $now = Get-Date
    $script:State = 'starting'
    $script:StateSince = $now
    $script:LastPos = -1.0
    $script:LastPosChange = $now
    $script:PlayStartedAt = $now
    $script:RedrawRequested = $true
    try {
        $script:Wmp.URL = $playTarget
        $script:Wmp.controls.play()
    } catch {
        Handle-YandexFailure 'ошибка запуска трека'
    }
}

function Start-YandexPlayback {
    param([int]$Index)
    if ($null -eq $script:Yandex -or $script:Yandex.Count -eq 0) { return }
    if ($Index -lt 0 -or $Index -ge $script:Yandex.Count) { return }
    if ($script:YandexWaveActive) { Stop-YandexWaveState }
    $track = $script:Yandex[$Index]
    Start-YandexTrackObject -Track $track -Index $Index -Wave $false
}

function Advance-YandexTrack {
    $mode = [string]$script:RepeatMode
    if ($script:YandexWaveActive) {
        if ($script:YandexWaveHold) { return }
        if ($mode -eq 'one' -and $script:YandexWaveTrack) {
            $script:YandexWaveFailStreak = 0
            $script:YandexWaveSkipAt = $null
            Start-YandexWaveTrack $script:YandexWaveTrack
            return
        }
        # Трек дослушан до конца: сообщаем ротору (иначе волна топчется на одних и тех же треках).
        if ($script:YandexWaveTrack) {
            $fsec = 0.0; $fid = ''
            try { if ($null -ne $script:YandexWaveTrack.PSObject.Properties['Duration'] -and $script:YandexWaveTrack.Duration -gt 0) { $fsec = [double]$script:YandexWaveTrack.Duration } } catch { $fsec = 0.0 }
            if ($fsec -le 0) { try { $fsec = [double]$script:TrackDuration } catch { $fsec = 0.0 } }
            try { if ($null -ne $script:YandexWaveTrack.PSObject.Properties['Id']) { $fid = [string]$script:YandexWaveTrack.Id } } catch { $fid = '' }
            try { [void](Send-YandexWaveFeedback -Type 'trackFinished' -TrackId $fid -TotalPlayedSeconds $fsec) } catch { }
        }
        $script:YandexWaveErr = ''
        if (-not (Next-YandexWaveTrack)) {
            $why = 'нет треков'
            if ($script:YandexWaveErr) { $why = $script:YandexWaveErr }
            Enter-YandexWaveHold $why
        }
        return
    }
    if ($null -eq $script:Yandex -or $script:Yandex.Count -eq 0) { Handle-YandexFailure 'список Яндекс Музыки пуст'; return }
    if ($mode -eq 'one' -and $script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Yandex.Count) {
        Start-YandexPlayback $script:CurrentIndex
        return
    }
    if ([bool]$script:ShuffleMode -and $script:Yandex.Count -gt 1) {
        $next = Get-ShuffleNextIndex -Tag 'yandex' -Count $script:Yandex.Count -Current $script:CurrentIndex -Auto
        if ($next -lt 0) { Complete-ListEnd; return }
        Start-YandexPlayback $next
        return
    }
    $next = $script:CurrentIndex + 1
    if ($next -ge $script:Yandex.Count) {
        if ($mode -eq 'off') { Complete-ListEnd; return }
        $next = 0
    }
    if ($next -lt 0) { $next = 0 }
    Start-YandexPlayback $next
}

function Update-YandexPlayer {
    $now = Get-Date
    $state = $script:State
    if ($state -eq 'failed' -and $script:YandexWaveActive -and $script:YandexWaveHold) {
        # Волна ждёт повторной попытки: по таймеру пробуем получить следующий трек, не выключая волну.
        if ($script:YandexWaveRetryAt -and $now -ge $script:YandexWaveRetryAt) {
            $script:YandexWaveRetryAt = $null
            $script:YandexWaveFailStreak = 0
            $script:YandexWaveSkipAt = $null
            $script:YandexWaveErr = ''
            $t = $null
            try { $t = Get-NextYandexWaveTrack } catch { $script:YandexWaveErr = $_.Exception.Message }
            if ($null -ne $t) {
                $script:YandexWaveRetryCount = 0
                $script:Message = ''
                $script:MessageUntil = [DateTime]::MinValue
                Start-YandexWaveTrack $t
            } else {
                $why = 'нет треков'
                if ($script:YandexWaveErr) { $why = $script:YandexWaveErr }
                Enter-YandexWaveHold $why
            }
        }
        return
    }
    if ($state -eq 'failed' -and $script:YandexWaveActive -and $script:YandexWaveTrack -and $script:YandexWaveSkipAt -and $now -ge $script:YandexWaveSkipAt) {
        $script:YandexWaveSkipAt = $null
        $script:Message = ''
        $script:MessageUntil = [DateTime]::MinValue
        $script:YandexWaveErr = ''
        $t = $null
        try { $t = Get-NextYandexWaveTrack } catch { $script:YandexWaveErr = $_.Exception.Message }
        if ($null -ne $t) {
            $script:YandexWaveHold = $false
            $script:YandexWaveRetryCount = 0
            Start-YandexWaveTrack $t
        } else {
            $why = 'нет треков'
            if ($script:YandexWaveErr) { $why = $script:YandexWaveErr }
            Enter-YandexWaveHold $why
        }
        return
    }
    $ps = Get-WmpPlayState
    if ($state -eq 'playing') {
        if ($ps -eq 3) {
            if ($script:YandexWaveActive -and $script:YandexWaveFailStreak -gt 0) { $script:YandexWaveFailStreak = 0; $script:YandexWaveSkipAt = $null }
            try { $d = [double]$script:Wmp.currentMedia.duration; if ($d -gt 0) { $script:TrackDuration = $d } } catch { }
            $pos = -1.0
            try { $pos = [double]$script:Wmp.controls.currentPosition } catch { }
            if ($pos -gt $script:LastPos + 0.05) { $script:LastPos = $pos; $script:LastPosChange = $now }
            elseif (($now - $script:LastPosChange).TotalSeconds -gt $script:StallTimeout) { Handle-YandexFailure 'нет данных'; return }
        }
        elseif ($ps -eq 2) { if (($now - $script:StateSince).TotalSeconds -gt 1.0) { $script:State = 'paused'; $script:StateSince = $now } }
        elseif ($ps -eq 1 -or $ps -eq 8) { Advance-YandexTrack }
        elseif ($ps -eq 6 -or $ps -eq 7 -or $ps -eq 9) { $script:State = 'buffering'; $script:StateSince = $now; $script:LastPos = -1.0 }
        else { Handle-YandexFailure 'поток завершён' }
    }
    elseif ($state -eq 'starting' -or $state -eq 'buffering') {
        if ($ps -eq 3) {
            $script:State = 'playing'; $script:StateSince = $now; $script:PlayStartedAt = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
            if ($script:YandexWaveActive -and $script:YandexWaveFailStreak -gt 0) { $script:YandexWaveFailStreak = 0; $script:YandexWaveSkipAt = $null }
            try { $d = [double]$script:Wmp.currentMedia.duration; if ($d -gt 0) { $script:TrackDuration = $d } } catch { }
        }
        elseif ($ps -eq 2) { $script:State = 'paused'; $script:StateSince = $now }
        elseif ($ps -eq 8) { Advance-YandexTrack }
        elseif ($ps -eq 9 -or $ps -eq 7 -or $ps -eq 6) {
            if (($now - $script:StateSince).TotalSeconds -gt $script:ConnectTimeout) { Handle-YandexFailure 'истекло время ожидания' }
        }
        elseif (($now - $script:StateSince).TotalSeconds -ge 1.2) { Handle-YandexFailure 'трек недоступен' }
    }
    elseif ($state -eq 'paused') {
        if ($ps -eq 3) {
            $script:State = 'playing'; $script:StateSince = $now; $script:PlayStartedAt = $now
            $script:LastPos = -1.0; $script:LastPosChange = $now
        }
        elseif ($ps -eq 1 -or $ps -eq 8) { Advance-YandexTrack }
    }
}

function Invoke-YandexSearch {
    param([string]$Query)
    $q = ([string]$Query).Trim()
    if (-not $q) { return }
    $script:YandexQuery = $q
    $script:YandexSearching = $true
    $script:YandexError = ''
    $script:Message = ''
    $script:MessageUntil = [DateTime]::MinValue
    $script:YandexPlaylistActive = $null
    $script:Yandex = [System.Collections.Generic.List[object]]::new()
    Show-DashboardNow
    try {
        $list = Get-YandexSearchList -Query $q
        $script:YandexSearchList = $list
        $script:YandexPlaylistActive = $null
        Set-YandexDisplayedList $list
        $script:YandexSearched = $true
        $count = $list.Count
        if ($script:Tab -eq 'yandex') {
            if ($script:CursorIndex -ge $count) { Set-Cursor ([Math]::Max(0, $count - 1)) }
            if ($script:CursorIndex -lt 0) { Set-Cursor 0 }
        }
        if ($script:YandexCursor -ge $count) { $script:YandexCursor = [Math]::Max(0, $count - 1) }
        if ($script:YandexCursor -lt 0) { $script:YandexCursor = 0 }
        if ($count -eq 0) { Set-Message "Яндекс Музыка: по запросу «$q» ничего не найдено." -DurationSeconds 4 }
        else { Set-Message "Яндекс Музыка: найдено треков - $count." -DurationSeconds 3 }
    } catch {
        $emptyList = [System.Collections.Generic.List[object]]::new()
        $script:YandexSearchList = $emptyList
        $script:YandexPlaylistActive = $null
        Set-YandexDisplayedList $emptyList
        $script:YandexSearched = $true
        $em = [string]$_.Exception.Message
        if ($em -notmatch '^Яндекс') { $em = 'Яндекс Музыка: ' + $em }
        $script:YandexError = $em
        if ($script:Tab -eq 'yandex') { Set-Cursor 0 }
        $script:YandexCursor = 0
        Set-Message $em -DurationSeconds 8 -IsError
    } finally {
        $script:YandexSearching = $false
        $script:RedrawRequested = $true
    }
}

function Invoke-YandexSearchPrompt {
    if (-not $script:Interactive) { return }
    $script:InputBuffer = ''
    $line = Read-ConsolePrompt 'Поиск Яндекс Музыки (Enter - найти, пустой ввод - отмена):'
    if ($null -eq $line) { return }
    $q = ([string]$line).Trim()
    if (-not $q) { return }
    Invoke-YandexSearch -Query $q
}

function Complete-YandexTokenPaste {
    # Ручная вставка токена Яндекса (из панели входа по Tab или из обычного приглашения).
    param([string]$Raw)
    $raw = ([string]$Raw).Trim()
    if (-not $raw) { return $false }
    $tok = Set-YandexToken $raw
    if (-not $tok) {
        Set-Message 'Токен не распознан. Вставьте сам токен, строку "OAuth ..." или ссылку с access_token=...' -IsError
        return $false
    }
    if ($script:YandexSaveError) { Set-Message ("Токен принят, но не сохранён в yandex-token.txt: " + $script:YandexSaveError) -DurationSeconds 8 -IsError }
    elseif ($script:YandexRefreshToken) { Set-Message 'Токен Яндекс Музыки сохранён (yandex-token.txt), срок действия продлевается автоматически.' -DurationSeconds 5 }
    else { Set-Message 'Токен Яндекс Музыки сохранён (yandex-token.txt).' -DurationSeconds 4 }
    # Сразу проверяем токен через API Яндекса, чтобы сразу показать, принят ли он.
    try { [void](Invoke-YandexApi -Path '/account/status') }
    catch {
        $em = [string]$_.Exception.Message
        if ($em -match 'недействителен|доступ запрещён|истёк') { Set-Message ('Токен сохранён, но Яндекс его не принял: ' + $em) -DurationSeconds 8 -IsError }
    }
    Resume-YandexWaveAfterAuth
    if ($script:Tab -eq 'yandex') { try { Enter-YandexTab } catch { } }
    $script:RedrawRequested = $true
    return $true
}

function Invoke-YandexTokenPrompt {
    if (-not $script:Interactive) { return }
    $script:InputBuffer = ''
    if (-not $script:UseUi) {
        $line = Read-ConsolePrompt 'Токен Яндекса: вставьте токен или "код" (автовход); Enter - отмена:'
        if ($null -eq $line) { return }
        $raw = ([string]$line).Trim()
        if (-not $raw) { return }
        if ($raw -match '^(?i)(код|code)$') {
            # Автоматический вход по коду: токен + refresh_token, продление без участия пользователя.
            [void](Invoke-YandexDeviceAuthFlow)
            return
        }
        [void](Complete-YandexTokenPaste -Raw $raw)
        return
    }
    # UI: окно входа по OAuth-ссылке (способ 2): Enter открывает браузер, Tab - вставить токен, Esc - отмена.
    $url = ''
    try { $url = [string]$script:YandexTokenAuthUrl } catch { $url = '' }
    if (-not $url) { $url = 'https://oauth.yandex.ru/authorize?response_type=token&client_id=c0ebe342af7d48fbbbfd0e84532a2b50' }
    $title = 'Яндекс Музыка - аккаунт'
    $hotkeys = 'Enter: открыть браузер . Tab: вставить токен . Esc: отмена'
    $status = 'Ожидаю токен: войди в браузере и нажми Tab, чтобы вставить токен.'
    $statusColor = 'Yellow'
    $lines = @(
        '1. Нажми Enter или открой в браузере ссылку (способ 2):',
        ('   ' + $url),
        '2. Войди в Яндекс-аккаунт и разреши доступ приложению.',
        '3. Скопируй из адресной строки значение access_token=... (или всю ссылку).',
        '4. Нажми Tab и вставь токен.'
    )
    Show-AuthPanel -Title $title -Lines $lines -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
    $done = $false
    while (-not $done) {
        $ev = $null
        try { $ev = Get-ConsoleInputEvent } catch { $ev = $null }
        if ($null -eq $ev) { Start-Sleep -Milliseconds 35; continue }
        if ($ev.Kind -ne 'key') { continue }
        $ki = $ev.Key
        if ($ki.Key -eq [ConsoleKey]::Escape) { break }
        if ($ki.Key -eq [ConsoleKey]::Enter) {
            if (Open-UrlInBrowser $url) {
                $status = 'Браузер открыт. После входа скопируй access_token из адресной строки и нажми Tab.'
                $statusColor = 'Yellow'
            } else {
                $status = 'Не удалось открыть браузер. Скопируй ссылку выше и открой её вручную.'
                $statusColor = 'Red'
            }
            Show-AuthPanel -Title $title -Lines $lines -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
            continue
        }
        if ($ki.Key -eq [ConsoleKey]::Tab) {
            $line = Read-ConsolePrompt 'Токен Яндекса (Enter - отмена):'
            if ($null -ne $line -and ([string]$line).Trim()) {
                if (Complete-YandexTokenPaste -Raw ([string]$line)) { $done = $true; break }
                $status = 'Токен не распознан. Вставьте токен или ссылку с access_token=... (Tab).'
                $statusColor = 'Red'
            }
            Show-AuthPanel -Title $title -Lines $lines -Status $status -StatusColor $statusColor -Hotkeys $hotkeys
            continue
        }
    }
    $script:RedrawRequested = $true
    try { [Console]::CursorVisible = $false } catch { }
}

function Show-YandexStatus {
    if (Get-YandexToken) {
        $extra = ''
        if (Get-YandexRefreshToken) { $extra = ' (вход по коду: токен продлевается автоматически)' }
        Write-Output ('Яндекс Музыка: токен сохранён (yandex-token.txt)' + $extra + '. Запустите .\Radio.ps1 -Tab Yandex, F - поиск, W - Моя волна.')
    } else {
        Write-Output 'Яндекс Музыка: токен не задан. На вкладке Яндекс Музыка нажмите K: введите "код" для автоматического входа или вставьте токен (см. YANDEX-README.txt).'
    }
}

# ============================== Обложки, VT-режим, прогресс ==============================

function Initialize-ConsoleVt {
    $script:VtEnabled = $false
    try {
        if (-not ('PsRadio.ConsoleVt' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace PsRadio {
    public static class ConsoleVt {
        [DllImport("kernel32.dll", SetLastError = true)] private static extern IntPtr GetStdHandle(int nStdHandle);
        [DllImport("kernel32.dll", SetLastError = true)] private static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);
        [DllImport("kernel32.dll", SetLastError = true)] private static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);
        public static bool Enable() {
            IntPtr h = GetStdHandle(-11);
            uint mode = 0;
            if (GetConsoleMode(h, out mode)) {
                if ((mode & 4u) == 4u) return true;
                return SetConsoleMode(h, mode | 4u);
            }
            return false;
        }
    }
}
'@
        }
        $script:VtEnabled = [PsRadio.ConsoleVt]::Enable()
    } catch { $script:VtEnabled = $false }
    if (-not $script:VtEnabled -and $env:WT_SESSION) { $script:VtEnabled = $true }
    $script:VtImages = $script:VtEnabled
}

function Initialize-ConsoleInput {
    # Низкоуровневый ввод консоли: клавиши + колесо мыши (ReadConsoleInput). Включает ENABLE_MOUSE_INPUT и отключает QuickEdit,
    # чтобы колесо мыши приходило в плеер (прокрутка списка; с зажатым Alt - громкость). Режим восстанавливается при выходе.
    $script:InputMouseEnabled = $false
    try {
        if (-not ('PsRadio.ConsoleInput' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace PsRadio {
    public sealed class InputEvent {
        public string Kind;
        public ConsoleKeyInfo Key;
        public int WheelDelta;
        public bool Alt;
        public bool Ctrl;
        public bool Shift;
    }
    public static class ConsoleInput {
        [StructLayout(LayoutKind.Sequential)] public struct COORD { public short X; public short Y; }
        [StructLayout(LayoutKind.Sequential)]
        public struct KEY_EVENT_RECORD {
            public int bKeyDown;
            public ushort wRepeatCount;
            public ushort wVirtualKeyCode;
            public ushort wVirtualScanCode;
            public ushort UnicodeChar;
            public uint dwControlKeyState;
        }
        [StructLayout(LayoutKind.Sequential)]
        public struct MOUSE_EVENT_RECORD {
            public COORD dwMousePosition;
            public uint dwButtonState;
            public uint dwControlKeyState;
            public uint dwEventFlags;
        }
        [StructLayout(LayoutKind.Explicit)]
        public struct INPUT_RECORD {
            [FieldOffset(0)] public ushort EventType;
            [FieldOffset(4)] public KEY_EVENT_RECORD KeyEvent;
            [FieldOffset(4)] public MOUSE_EVENT_RECORD MouseEvent;
        }
        [DllImport("kernel32.dll", SetLastError = true)] private static extern IntPtr GetStdHandle(int nStdHandle);
        [DllImport("kernel32.dll", SetLastError = true)] private static extern bool GetConsoleMode(IntPtr h, out uint mode);
        [DllImport("kernel32.dll", SetLastError = true)] private static extern bool SetConsoleMode(IntPtr h, uint mode);
        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] private static extern bool ReadConsoleInputW(IntPtr h, [Out] INPUT_RECORD[] buf, uint len, out uint read);
        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] private static extern bool PeekConsoleInputW(IntPtr h, [Out] INPUT_RECORD[] buf, uint len, out uint read);
        private static uint origMode = 0;
        private static bool mouseOn = false;
        public static bool EnableMouse() {
            IntPtr h = GetStdHandle(-10);
            uint mode = 0;
            if (!GetConsoleMode(h, out mode)) return false;
            uint newMode = (mode | 0x0080u | 0x0010u) & ~0x0040u;
            if (!SetConsoleMode(h, newMode)) return false;
            origMode = mode; mouseOn = true;
            return true;
        }
        public static void RestoreMode() {
            if (!mouseOn) return;
            try { SetConsoleMode(GetStdHandle(-10), origMode); } catch { }
            mouseOn = false;
        }
        public static InputEvent ReadEvent() {
            try {
                IntPtr h = GetStdHandle(-10);
                INPUT_RECORD[] rec = new INPUT_RECORD[1];
                uint read = 0;
                while (true) {
                    if (!PeekConsoleInputW(h, rec, 1, out read) || read == 0) return null;
                    if (!ReadConsoleInputW(h, rec, 1, out read) || read == 0) return null;
                    ushort et = rec[0].EventType;
                    if (et == 1) {
                        KEY_EVENT_RECORD k = rec[0].KeyEvent;
                        if (k.bKeyDown == 0) continue;
                        uint st = k.dwControlKeyState;
                        bool alt = (st & 0x0003u) != 0;
                        bool ctrl = (st & 0x000Cu) != 0;
                        bool shift = (st & 0x0010u) != 0;
                        InputEvent ev = new InputEvent();
                        ev.Kind = "key";
                        ev.Alt = alt; ev.Ctrl = ctrl; ev.Shift = shift;
                        ev.Key = new ConsoleKeyInfo((char)k.UnicodeChar, (ConsoleKey)k.wVirtualKeyCode, shift, alt, ctrl);
                        return ev;
                    }
                    if (et == 2) {
                        MOUSE_EVENT_RECORD m = rec[0].MouseEvent;
                        if ((m.dwEventFlags & 0x0004u) != 0) {
                            short delta = unchecked((short)(m.dwButtonState >> 16));
                            uint st = m.dwControlKeyState;
                            InputEvent ev = new InputEvent();
                            ev.Kind = "wheel";
                            ev.WheelDelta = (int)delta;
                            ev.Alt = (st & 0x0003u) != 0;
                            ev.Ctrl = (st & 0x000Cu) != 0;
                            ev.Shift = (st & 0x0010u) != 0;
                            return ev;
                        }
                        continue;
                    }
                    continue;
                }
            } catch { return null; }
        }
    }
}
'@
        }
        if ($script:Interactive -and $script:UseUi) {
            try { $script:InputMouseEnabled = [bool][PsRadio.ConsoleInput]::EnableMouse() } catch { $script:InputMouseEnabled = $false }
        }
    } catch { }
}

function Close-ConsoleInput {
    try { if ('PsRadio.ConsoleInput' -as [type]) { [PsRadio.ConsoleInput]::RestoreMode() } } catch { }
}

function Get-ConsoleInputEvent {
    # Неблокирующее чтение одного события ввода: Kind='key' (Key) или Kind='wheel' (WheelDelta, Alt), либо $null.
    if ('PsRadio.ConsoleInput' -as [type]) {
        try { return [PsRadio.ConsoleInput]::ReadEvent() } catch { return $null }
    }
    try {
        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            return [pscustomobject]@{ Kind = 'key'; Key = $k; WheelDelta = 0; Alt = $false; Ctrl = $false; Shift = $false }
        }
    } catch { }
    return $null
}

function Initialize-CoverArt {
    try { Add-Type -AssemblyName System.Drawing -ErrorAction Stop } catch { }
    try {
        if (-not ('PsRadio.CoverReader' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Text;
namespace PsRadio {
    public static class CoverReader {
        public static byte[] ReadEmbedded(string path) {
            try {
                if (String.IsNullOrEmpty(path) || !File.Exists(path)) return null;
                using (FileStream fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite)) {
                    byte[] head = new byte[10];
                    int n = fs.Read(head, 0, 10);
                    if (n < 10) return null;
                    if (head[0] == (byte)'I' && head[1] == (byte)'D' && head[2] == (byte)'3') {
                        int major = head[3];
                        int flags = head[5];
                        int size = ((head[6] & 0x7F) << 21) | ((head[7] & 0x7F) << 14) | ((head[8] & 0x7F) << 7) | (head[9] & 0x7F);
                        if (size <= 0 || size > 40 * 1024 * 1024) return null;
                        byte[] tag = new byte[size];
                        int got = 0;
                        while (got < size) {
                            int r = fs.Read(tag, got, size - got);
                            if (r <= 0) break;
                            got += r;
                        }
                        if (got < 16) return null;
                        int pos = 0;
                        if ((flags & 0x40) != 0) {
                            if (got < 4) return null;
                            if (major == 3) {
                                int ext = (tag[0] << 24) | (tag[1] << 16) | (tag[2] << 8) | tag[3];
                                pos = 4 + ext;
                            } else {
                                int ext = ((tag[0] & 0x7F) << 21) | ((tag[1] & 0x7F) << 14) | ((tag[2] & 0x7F) << 7) | (tag[3] & 0x7F);
                                pos = ext;
                            }
                            if (pos < 0 || pos >= got) return null;
                        }
                        if (major == 2) {
                            while (pos + 6 <= got) {
                                if (tag[pos] == 0) break;
                                string id = Encoding.ASCII.GetString(tag, pos, 3);
                                int fsize = (tag[pos + 3] << 16) | (tag[pos + 4] << 8) | tag[pos + 5];
                                int dataStart = pos + 6;
                                if (fsize <= 0 || dataStart + fsize > got) break;
                                if (id == "PIC") {
                                    byte[] pic = ParsePicV2(tag, dataStart, fsize);
                                    if (pic != null) return pic;
                                }
                                pos = dataStart + fsize;
                            }
                        } else {
                            while (pos + 10 <= got) {
                                if (tag[pos] == 0) break;
                                string id = Encoding.ASCII.GetString(tag, pos, 4);
                                int fsize;
                                if (major >= 4) fsize = ((tag[pos + 4] & 0x7F) << 21) | ((tag[pos + 5] & 0x7F) << 14) | ((tag[pos + 6] & 0x7F) << 7) | (tag[pos + 7] & 0x7F);
                                else fsize = (tag[pos + 4] << 24) | (tag[pos + 5] << 16) | (tag[pos + 6] << 8) | tag[pos + 7];
                                int dataStart = pos + 10;
                                if (fsize <= 0 || dataStart + fsize > got) break;
                                if (id == "APIC") {
                                    byte[] pic = ParseApic(tag, dataStart, fsize);
                                    if (pic != null) return pic;
                                }
                                pos = dataStart + fsize;
                            }
                        }
                        return null;
                    }
                    if (head[0] == (byte)'f' && head[1] == (byte)'L' && head[2] == (byte)'a' && head[3] == (byte)'C') {
                        fs.Position = 4;
                        byte[] bh = new byte[4];
                        while (true) {
                            if (fs.Read(bh, 0, 4) < 4) break;
                            bool last = (bh[0] & 0x80) != 0;
                            int type = bh[0] & 0x7F;
                            int len = (bh[1] << 16) | (bh[2] << 8) | bh[3];
                            if (len < 0 || len > 40 * 1024 * 1024) break;
                            if (type == 6) {
                                byte[] blk = new byte[len];
                                int got = 0;
                                while (got < len) { int r = fs.Read(blk, got, len - got); if (r <= 0) break; got += r; }
                                if (got < 32) return null;
                                int p = 4;
                                int mimeLen = (blk[p] << 24) | (blk[p + 1] << 16) | (blk[p + 2] << 8) | blk[p + 3]; p += 4 + mimeLen;
                                if (p + 4 > got) return null;
                                int descLen = (blk[p] << 24) | (blk[p + 1] << 16) | (blk[p + 2] << 8) | blk[p + 3]; p += 4 + descLen;
                                p += 16;
                                if (p + 4 > got) return null;
                                int dataLen = (blk[p] << 24) | (blk[p + 1] << 16) | (blk[p + 2] << 8) | blk[p + 3]; p += 4;
                                if (dataLen <= 0 || p + dataLen > got) return null;
                                byte[] data = new byte[dataLen];
                                Buffer.BlockCopy(blk, p, data, 0, dataLen);
                                return data;
                            } else {
                                fs.Position += len;
                            }
                            if (last) break;
                        }
                    }
                }
            } catch { }
            return null;
        }

        public static string[] ReadTags(string path) {
            string artist = "", title = "", album = "";
            try {
                if (String.IsNullOrEmpty(path) || !File.Exists(path)) return new string[] { "", "", "" };
                using (FileStream fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite)) {
                    byte[] head = new byte[10];
                    int n = fs.Read(head, 0, 10);
                    if (n < 10) return new string[] { "", "", "" };
                    if (head[0] == (byte)'I' && head[1] == (byte)'D' && head[2] == (byte)'3') {
                        int major = head[3];
                        int flags = head[5];
                        int size = ((head[6] & 0x7F) << 21) | ((head[7] & 0x7F) << 14) | ((head[8] & 0x7F) << 7) | (head[9] & 0x7F);
                        if (size <= 0 || size > 40 * 1024 * 1024) return new string[] { "", "", "" };
                        byte[] tag = new byte[size];
                        int got = 0;
                        while (got < size) { int r = fs.Read(tag, got, size - got); if (r <= 0) break; got += r; }
                        if (got < 16) return new string[] { "", "", "" };
                        int pos = 0;
                        if ((flags & 0x40) != 0) {
                            if (got < 4) return new string[] { "", "", "" };
                            int ext;
                            if (major == 3) { ext = (tag[0] << 24) | (tag[1] << 16) | (tag[2] << 8) | tag[3]; pos = 4 + ext; }
                            else { ext = ((tag[0] & 0x7F) << 21) | ((tag[1] & 0x7F) << 14) | ((tag[2] & 0x7F) << 7) | (tag[3] & 0x7F); pos = ext; }
                            if (pos < 0 || pos >= got) return new string[] { "", "", "" };
                        }
                        if (major == 2) {
                            while (pos + 6 <= got) {
                                if (tag[pos] == 0) break;
                                string id = Encoding.ASCII.GetString(tag, pos, 3);
                                int fsize = (tag[pos + 3] << 16) | (tag[pos + 4] << 8) | tag[pos + 5];
                                int ds = pos + 6;
                                if (fsize <= 0 || ds + fsize > got) break;
                                if (id == "TP1" && artist.Length == 0) artist = DecodeText(tag, ds, fsize);
                                else if (id == "TT2" && title.Length == 0) title = DecodeText(tag, ds, fsize);
                                else if (id == "TAL" && album.Length == 0) album = DecodeText(tag, ds, fsize);
                                pos = ds + fsize;
                            }
                        } else {
                            while (pos + 10 <= got) {
                                if (tag[pos] == 0) break;
                                string id = Encoding.ASCII.GetString(tag, pos, 4);
                                int fsize;
                                if (major >= 4) fsize = ((tag[pos + 4] & 0x7F) << 21) | ((tag[pos + 5] & 0x7F) << 14) | ((tag[pos + 6] & 0x7F) << 7) | (tag[pos + 7] & 0x7F);
                                else fsize = (tag[pos + 4] << 24) | (tag[pos + 5] << 16) | (tag[pos + 6] << 8) | tag[pos + 7];
                                int ds = pos + 10;
                                if (fsize <= 0 || ds + fsize > got) break;
                                if (id == "TPE1" && artist.Length == 0) artist = DecodeText(tag, ds, fsize);
                                else if (id == "TIT2" && title.Length == 0) title = DecodeText(tag, ds, fsize);
                                else if (id == "TALB" && album.Length == 0) album = DecodeText(tag, ds, fsize);
                                pos = ds + fsize;
                            }
                        }
                    } else if (head[0] == (byte)'f' && head[1] == (byte)'L' && head[2] == (byte)'a' && head[3] == (byte)'C') {
                        fs.Position = 4;
                        byte[] bh = new byte[4];
                        while (true) {
                            if (fs.Read(bh, 0, 4) < 4) break;
                            bool last = (bh[0] & 0x80) != 0;
                            int type = bh[0] & 0x7F;
                            int len = (bh[1] << 16) | (bh[2] << 8) | bh[3];
                            if (len < 0 || len > 4 * 1024 * 1024) break;
                            if (type == 4) {
                                byte[] blk = new byte[len];
                                int got = 0;
                                while (got < len) { int r = fs.Read(blk, got, len - got); if (r <= 0) break; got += r; }
                                int p = 0;
                                if (p + 4 <= got) {
                                    int vlen = blk[p] | (blk[p + 1] << 8) | (blk[p + 2] << 16) | (blk[p + 3] << 24); p += 4 + vlen;
                                    if (p + 4 <= got) {
                                        int cnt = blk[p] | (blk[p + 1] << 8) | (blk[p + 2] << 16) | (blk[p + 3] << 24); p += 4;
                                        for (int i = 0; i < cnt && p + 4 <= got; i++) {
                                            int clen = blk[p] | (blk[p + 1] << 8) | (blk[p + 2] << 16) | (blk[p + 3] << 24); p += 4;
                                            if (clen < 0 || p + clen > got) break;
                                            string entry = Encoding.UTF8.GetString(blk, p, clen);
                                            p += clen;
                                            int eq = entry.IndexOf('=');
                                            if (eq <= 0) continue;
                                            string k = entry.Substring(0, eq).ToUpperInvariant();
                                            string v = entry.Substring(eq + 1).Trim();
                                            if (k == "ARTIST" && v.Length > 0) { if (artist.Length == 0) artist = v; }
                                            else if (k == "TITLE" && v.Length > 0) { if (title.Length == 0) title = v; }
                                            else if (k == "ALBUM" && v.Length > 0) { if (album.Length == 0) album = v; }
                                        }
                                    }
                                }
                            } else {
                                fs.Position += len;
                            }
                            if (last) break;
                        }
                    }
                }
            } catch { }
            return new string[] { artist.Trim(), title.Trim(), album.Trim() };
        }

        private static string DecodeText(byte[] tag, int start, int size) {
            if (size <= 0) return "";
            int end = start + size;
            if (end > tag.Length) end = tag.Length;
            byte enc = tag[start];
            int p = start + 1;
            if (p >= end) return "";
            int len = end - p;
            string s;
            if (enc == 1) {
                if (len >= 2 && tag[p] == 0xFE && tag[p + 1] == 0xFF) s = Encoding.BigEndianUnicode.GetString(tag, p + 2, len - 2);
                else if (len >= 2 && tag[p] == 0xFF && tag[p + 1] == 0xFE) s = Encoding.Unicode.GetString(tag, p + 2, len - 2);
                else s = Encoding.Unicode.GetString(tag, p, len);
            } else if (enc == 2) s = Encoding.BigEndianUnicode.GetString(tag, p, len);
            else if (enc == 3) s = Encoding.UTF8.GetString(tag, p, len);
            else s = Encoding.GetEncoding(28591).GetString(tag, p, len);
            int z = s.IndexOf('\0');
            if (z >= 0) s = s.Substring(0, z);
            return s.Trim();
        }

        private static byte[] ParseApic(byte[] tag, int start, int size) {
            int end = start + size;
            int p = start;
            if (p >= end) return null;
            byte enc = tag[p]; p++;
            while (p < end && tag[p] != 0) p++;
            if (p >= end) return null;
            p++;
            if (p >= end) return null;
            p++;
            if (enc == 1 || enc == 2) {
                while (p + 1 < end && !(tag[p] == 0 && tag[p + 1] == 0)) p += 2;
                p += 2;
            } else {
                while (p < end && tag[p] != 0) p++;
                p++;
            }
            if (p < start || p >= end) return null;
            int len = end - p;
            if (len <= 8) return null;
            byte[] data = new byte[len];
            Buffer.BlockCopy(tag, p, data, 0, len);
            return data;
        }

        private static byte[] ParsePicV2(byte[] tag, int start, int size) {
            int end = start + size;
            int p = start;
            if (p >= end) return null;
            byte enc = tag[p]; p += 4;
            if (p >= end) return null;
            if (enc == 1 || enc == 2) {
                while (p + 1 < end && !(tag[p] == 0 && tag[p + 1] == 0)) p += 2;
                p += 2;
            } else {
                while (p < end && tag[p] != 0) p++;
                p++;
            }
            if (p < start || p >= end) return null;
            int len = end - p;
            if (len <= 8) return null;
            byte[] data = new byte[len];
            Buffer.BlockCopy(tag, p, data, 0, len);
            return data;
        }

        // Текст песни из тегов: ID3v2 USLT / TXXX(LYRICS) или FLAC VORBIS_COMMENT (LYRICS / UNSYNCEDLYRICS).
        public static string ReadLyrics(string path) {
            try {
                if (String.IsNullOrEmpty(path) || !File.Exists(path)) return "";
                using (FileStream fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite)) {
                    byte[] head = new byte[10];
                    int n = fs.Read(head, 0, 10);
                    if (n < 10) return "";
                    if (head[0] == (byte)'I' && head[1] == (byte)'D' && head[2] == (byte)'3') {
                        int major = head[3];
                        int flags = head[5];
                        int size = ((head[6] & 0x7F) << 21) | ((head[7] & 0x7F) << 14) | ((head[8] & 0x7F) << 7) | (head[9] & 0x7F);
                        if (size <= 0 || size > 40 * 1024 * 1024) return "";
                        byte[] tag = new byte[size];
                        int got = 0;
                        while (got < size) { int r = fs.Read(tag, got, size - got); if (r <= 0) break; got += r; }
                        if (got < 16) return "";
                        int pos = 0;
                        if ((flags & 0x40) != 0) {
                            if (got < 4) return "";
                            int ext;
                            if (major == 3) { ext = (tag[0] << 24) | (tag[1] << 16) | (tag[2] << 8) | tag[3]; pos = 4 + ext; }
                            else { ext = ((tag[0] & 0x7F) << 21) | ((tag[1] & 0x7F) << 14) | ((tag[2] & 0x7F) << 7) | (tag[3] & 0x7F); pos = ext; }
                            if (pos < 0 || pos >= got) return "";
                        }
                        if (major == 2) {
                            while (pos + 6 <= got) {
                                if (tag[pos] == 0) break;
                                string id = Encoding.ASCII.GetString(tag, pos, 3);
                                int fsize = (tag[pos + 3] << 16) | (tag[pos + 4] << 8) | tag[pos + 5];
                                int ds = pos + 6;
                                if (fsize <= 0 || ds + fsize > got) break;
                                if (id == "ULT") { string s = DecodeUslt(tag, ds, fsize); if (s.Length > 0) return s; }
                                pos = ds + fsize;
                            }
                        } else {
                            while (pos + 10 <= got) {
                                if (tag[pos] == 0) break;
                                string id = Encoding.ASCII.GetString(tag, pos, 4);
                                int fsize;
                                if (major >= 4) fsize = ((tag[pos + 4] & 0x7F) << 21) | ((tag[pos + 5] & 0x7F) << 14) | ((tag[pos + 6] & 0x7F) << 7) | (tag[pos + 7] & 0x7F);
                                else fsize = (tag[pos + 4] << 24) | (tag[pos + 5] << 16) | (tag[pos + 6] << 8) | tag[pos + 7];
                                int ds = pos + 10;
                                if (fsize <= 0 || ds + fsize > got) break;
                                if (id == "USLT") { string s = DecodeUslt(tag, ds, fsize); if (s.Length > 0) return s; }
                                else if (id == "TXXX") { string s2 = DecodeTxxxLyrics(tag, ds, fsize); if (s2.Length > 0) return s2; }
                                pos = ds + fsize;
                            }
                        }
                    } else if (head[0] == (byte)'f' && head[1] == (byte)'L' && head[2] == (byte)'a' && head[3] == (byte)'C') {
                        fs.Position = 4;
                        byte[] bh = new byte[4];
                        while (true) {
                            if (fs.Read(bh, 0, 4) < 4) break;
                            bool last = (bh[0] & 0x80) != 0;
                            int type = bh[0] & 0x7F;
                            int len = (bh[1] << 16) | (bh[2] << 8) | bh[3];
                            if (len < 0 || len > 16 * 1024 * 1024) break;
                            if (type == 4) {
                                byte[] blk = new byte[len];
                                int got = 0;
                                while (got < len) { int r = fs.Read(blk, got, len - got); if (r <= 0) break; got += r; }
                                int p = 0;
                                if (p + 4 <= got) {
                                    int vlen = blk[p] | (blk[p + 1] << 8) | (blk[p + 2] << 16) | (blk[p + 3] << 24); p += 4 + vlen;
                                    if (p + 4 <= got) {
                                        int cnt = blk[p] | (blk[p + 1] << 8) | (blk[p + 2] << 16) | (blk[p + 3] << 24); p += 4;
                                        for (int i = 0; i < cnt && p + 4 <= got; i++) {
                                            int clen = blk[p] | (blk[p + 1] << 8) | (blk[p + 2] << 16) | (blk[p + 3] << 24); p += 4;
                                            if (clen < 0 || p + clen > got) break;
                                            string entry = Encoding.UTF8.GetString(blk, p, clen);
                                            p += clen;
                                            int eq = entry.IndexOf('=');
                                            if (eq <= 0) continue;
                                            string k = entry.Substring(0, eq).ToUpperInvariant();
                                            string v = entry.Substring(eq + 1);
                                            if ((k == "LYRICS" || k == "UNSYNCEDLYRICS" || k == "UNSYNCED LYRICS" || k == "SYNCEDLYRICS") && v.Trim().Length > 0) {
                                                return v.Replace("\r\n", "\n").Replace('\r', '\n').Trim();
                                            }
                                        }
                                    }
                                }
                            } else {
                                fs.Position += len;
                            }
                            if (last) break;
                        }
                    }
                }
            } catch { }
            return "";
        }

        private static string DecodeUslt(byte[] tag, int start, int size) {
            int end = start + size;
            if (end > tag.Length) end = tag.Length;
            if (start + 4 > end) return "";
            byte enc = tag[start];
            int p = start + 4;
            if (enc == 1 || enc == 2) {
                while (p + 1 < end && !(tag[p] == 0 && tag[p + 1] == 0)) p += 2;
                p += 2;
            } else {
                while (p < end && tag[p] != 0) p++;
                p++;
            }
            if (p >= end) return "";
            int len = end - p;
            string s;
            if (enc == 1) {
                if (len >= 2 && tag[p] == 0xFE && tag[p + 1] == 0xFF) s = Encoding.BigEndianUnicode.GetString(tag, p + 2, len - 2);
                else if (len >= 2 && tag[p] == 0xFF && tag[p + 1] == 0xFE) s = Encoding.Unicode.GetString(tag, p + 2, len - 2);
                else s = Encoding.Unicode.GetString(tag, p, len);
            } else if (enc == 2) s = Encoding.BigEndianUnicode.GetString(tag, p, len);
            else if (enc == 3) s = Encoding.UTF8.GetString(tag, p, len);
            else s = Encoding.GetEncoding(28591).GetString(tag, p, len);
            int z = s.IndexOf('\0'); if (z >= 0) s = s.Substring(0, z);
            return s.Replace("\r\n", "\n").Replace('\r', '\n').Trim();
        }

        private static string DecodeTxxxLyrics(byte[] tag, int start, int size) {
            try {
                int end = start + size; if (end > tag.Length) end = tag.Length;
                if (start + 1 > end) return "";
                byte enc = tag[start];
                int p = start + 1;
                string desc;
                int textStart;
                if (enc == 1 || enc == 2) {
                    int q = p;
                    while (q + 1 < end && !(tag[q] == 0 && tag[q + 1] == 0)) q += 2;
                    desc = enc == 1 ? Encoding.Unicode.GetString(tag, p, q - p) : Encoding.BigEndianUnicode.GetString(tag, p, q - p);
                    textStart = q + 2;
                } else {
                    int q = p;
                    while (q < end && tag[q] != 0) q++;
                    desc = enc == 3 ? Encoding.UTF8.GetString(tag, p, q - p) : Encoding.GetEncoding(28591).GetString(tag, p, q - p);
                    textStart = q + 1;
                }
                string d = desc.Trim().ToUpperInvariant();
                if (!(d == "LYRICS" || d.StartsWith("LYRICS:") || d == "UNSYNCEDLYRICS" || d == "UNSYNCED LYRICS")) return "";
                if (textStart >= end) return "";
                int len = end - textStart;
                string s;
                if (enc == 1) s = Encoding.Unicode.GetString(tag, textStart, len);
                else if (enc == 2) s = Encoding.BigEndianUnicode.GetString(tag, textStart, len);
                else if (enc == 3) s = Encoding.UTF8.GetString(tag, textStart, len);
                else s = Encoding.GetEncoding(28591).GetString(tag, textStart, len);
                int z = s.IndexOf('\0'); if (z >= 0) s = s.Substring(0, z);
                return s.Replace("\r\n", "\n").Replace('\r', '\n').Trim();
            } catch { return ""; }
        }
    }
}
'@
        }
    } catch { }
    try {
        if (-not ('PsRadio.CoverRenderer' -as [type])) {
            Add-Type -ReferencedAssemblies 'System.Drawing' -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using System.Text;
namespace PsRadio {
    public sealed class PixelArt {
        public int Size;
        public int Width;
        public int Height;
        public byte[] R;
        public byte[] G;
        public byte[] B;
    }

    public static class CoverRenderer {
        private const char HALF = (char)0x2580;
        private const char LOWER = (char)0x2584;
        private const string RAMP = " .,:;~-=+*!?|/\\()[]{}<>#%&@$";
        private const string ESC = "\u001b";

        private static byte ToByte(double v) { int i = (int)Math.Round(v); if (i < 0) i = 0; if (i > 255) i = 255; return (byte)i; }
        private static int clampInt(int v, int lo, int hi) { if (v < lo) return lo; if (v > hi) return hi; return v; }

        // ---------- загрузка и уменьшение изображения ----------
        private static int[] LoadPixels(Bitmap bmp, out int w, out int h) {
            w = bmp.Width; h = bmp.Height;
            int[] px = new int[w * h];
            using (Bitmap b = new Bitmap(w, h, PixelFormat.Format32bppArgb)) {
                using (Graphics g = Graphics.FromImage(b)) {
                    g.Clear(Color.Black);
                    g.InterpolationMode = InterpolationMode.HighQualityBilinear;
                    g.DrawImage(bmp, 0, 0, w, h);
                }
                BitmapData d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
                try {
                    for (int y = 0; y < h; y++) {
                        Marshal.Copy(IntPtr.Add(d.Scan0, y * d.Stride), px, y * w, w);
                    }
                } finally { b.UnlockBits(d); }
            }
            return px;
        }

        private static double[] DownsampleRegion(int[] px, int sw, int sh, int rx, int ry, int rw, int rh, int dw, int dh) {
            double[] res = new double[dw * dh * 3];
            int rx1 = rx + rw, ry1 = ry + rh;
            for (int dy = 0; dy < dh; dy++) {
                int y0 = ry + dy * rh / dh; int y1 = ry + (dy + 1) * rh / dh; if (y1 <= y0) y1 = y0 + 1; if (y1 > ry1) y1 = ry1;
                for (int dx = 0; dx < dw; dx++) {
                    int x0 = rx + dx * rw / dw; int x1 = rx + (dx + 1) * rw / dw; if (x1 <= x0) x1 = x0 + 1; if (x1 > rx1) x1 = rx1;
                    long sr = 0, sg = 0, sb = 0; int n = 0;
                    for (int y = y0; y < y1; y++) {
                        int row = y * sw;
                        for (int x = x0; x < x1; x++) {
                            int c = px[row + x];
                            sr += (c >> 16) & 255; sg += (c >> 8) & 255; sb += c & 255; n++;
                        }
                    }
                    int o = (dy * dw + dx) * 3;
                    res[o] = (double)sr / n; res[o + 1] = (double)sg / n; res[o + 2] = (double)sb / n;
                }
            }
            return res;
        }

        private static void BoostColor(ref double r, ref double g, ref double b) {
            double l = 0.299 * r + 0.587 * g + 0.114 * b;
            r = l + (r - l) * 1.10 + 3.0; g = l + (g - l) * 1.10 + 3.0; b = l + (b - l) * 1.10 + 3.0;
            r = (r - 128.0) * 1.03 + 128.0; g = (g - 128.0) * 1.03 + 128.0; b = (b - 128.0) * 1.03 + 128.0;
            if (r < 0) r = 0; if (r > 255) r = 255;
            if (g < 0) g = 0; if (g > 255) g = 255;
            if (b < 0) b = 0; if (b > 255) b = 255;
        }

        // ---------- максимальное качество: полноцветная текстура обложки (24 бита, без палитры и дизеринга) ----------
        private static void UnsharpMask(double[] sr, double[] sg, double[] sb, double[] dr, double[] dg, double[] db, int W, int H, double amount) {
            // 3x3 гауссово размытие (1-2-1) и подчёркивание разницы: возвращает края чёткими.
            for (int y = 0; y < H; y++) {
                for (int x = 0; x < W; x++) {
                    int i = y * W + x;
                    double ar = 0, ag = 0, ab = 0, wsum = 0;
                    for (int dy = -1; dy <= 1; dy++) {
                        int yy = y + dy; if (yy < 0) yy = 0; if (yy >= H) yy = H - 1;
                        int wy = (dy == 0) ? 2 : 1;
                        for (int dx = -1; dx <= 1; dx++) {
                            int xx = x + dx; if (xx < 0) xx = 0; if (xx >= W) xx = W - 1;
                            double w = wy * ((dx == 0) ? 2 : 1);
                            int j = yy * W + xx;
                            ar += sr[j] * w; ag += sg[j] * w; ab += sb[j] * w; wsum += w;
                        }
                    }
                    ar /= wsum; ag /= wsum; ab /= wsum;
                    double vr = sr[i] + amount * (sr[i] - ar);
                    double vg = sg[i] + amount * (sg[i] - ag);
                    double vb = sb[i] + amount * (sb[i] - ab);
                    if (vr < 0) vr = 0; if (vr > 255) vr = 255;
                    if (vg < 0) vg = 0; if (vg > 255) vg = 255;
                    if (vb < 0) vb = 0; if (vb > 255) vb = 255;
                    dr[i] = vr; dg[i] = vg; db[i] = vb;
                }
            }
        }

        private static void UnsharpTexture(double[] r, double[] g, double[] b, int W, int H, double amount) {
            double[] tr = new double[W * H], tg = new double[W * H], tb = new double[W * H];
            UnsharpMask(r, g, b, tr, tg, tb, W, H, amount);
            Array.Copy(tr, r, W * H); Array.Copy(tg, g, W * H); Array.Copy(tb, b, W * H);
        }

        // Высококачественная полноцветная текстура: центр-кроп по пропорциям, усреднение по площади (при уменьшении)
        // или бикубика HighQualityBicubic (при увеличении), лёгкое повышение резкости и насыщенности.
        // Без палитры (64 цвета) и без дизеринга - в терминал выводится настоящий 24-битный цвет каждого пикселя.
        public static PixelArt MakeCoverArt(Bitmap bmp, int width, int height) {
            if (width < 4) width = 4;
            if (height < 4) height = 4;
            int sw = bmp.Width, sh = bmp.Height;
            double targetAspect = (double)width / height;
            double srcAspect = (double)sw / sh;
            int rx = 0, ry = 0, rw = sw, rh = sh;
            if (srcAspect > targetAspect + 1e-6) {
                rw = (int)Math.Round(sh * targetAspect); if (rw < 1) rw = 1; if (rw > sw) rw = sw;
                rx = (sw - rw) / 2;
            } else if (srcAspect < targetAspect - 1e-6) {
                rh = (int)Math.Round(sw / targetAspect); if (rh < 1) rh = 1; if (rh > sh) rh = sh;
                ry = (sh - rh) / 2;
            }
            int n = width * height;
            double[] fr = new double[n], fg = new double[n], fb = new double[n];
            if (rw >= width && rh >= height) {
                // уменьшение: усреднение по площади (бокс-фильтр) - без алиасинга и без потери мелких деталей
                int[] srcPx = LoadPixels(bmp, out sw, out sh);
                double[] small = DownsampleRegion(srcPx, sw, sh, rx, ry, rw, rh, width, height);
                for (int i = 0; i < n; i++) { fr[i] = small[i * 3]; fg[i] = small[i * 3 + 1]; fb[i] = small[i * 3 + 2]; }
                UnsharpTexture(fr, fg, fb, width, height, 0.70);
            } else {
                // увеличение/почти 1:1: бикубическая интерполяция высокого качества
                using (Bitmap dst = new Bitmap(width, height, PixelFormat.Format32bppArgb)) {
                    using (Graphics g = Graphics.FromImage(dst)) {
                        g.Clear(Color.Black);
                        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                        g.CompositingQuality = CompositingQuality.HighQuality;
                        g.SmoothingMode = SmoothingMode.None;
                        using (ImageAttributes ia = new ImageAttributes()) {
                            ia.SetWrapMode(WrapMode.TileFlipXY);
                            Rectangle dest = new Rectangle(0, 0, width, height);
                            g.DrawImage(bmp, dest, rx, ry, rw, rh, GraphicsUnit.Pixel, ia);
                        }
                    }
                    BitmapData d = dst.LockBits(new Rectangle(0, 0, width, height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
                    try {
                        int[] row = new int[width];
                        for (int y = 0; y < height; y++) {
                            Marshal.Copy(IntPtr.Add(d.Scan0, y * d.Stride), row, 0, width);
                            for (int x = 0; x < width; x++) {
                                int c = row[x]; int i = y * width + x;
                                fr[i] = (c >> 16) & 255; fg[i] = (c >> 8) & 255; fb[i] = c & 255;
                            }
                        }
                    } finally { dst.UnlockBits(d); }
                }
                UnsharpTexture(fr, fg, fb, width, height, 0.55);
            }
            PixelArt art = new PixelArt();
            art.Size = width; art.Width = width; art.Height = height;
            art.R = new byte[n]; art.G = new byte[n]; art.B = new byte[n];
            for (int i = 0; i < n; i++) {
                double r = fr[i], g = fg[i], b = fb[i];
                // лёгкая насыщенность/контраст (как у настоящих обложек), без сдвига яркости
                double l = 0.299 * r + 0.587 * g + 0.114 * b;
                r = l + (r - l) * 1.06; g = l + (g - l) * 1.06; b = l + (b - l) * 1.06;
                r = (r - 128.0) * 1.02 + 128.0; g = (g - 128.0) * 1.02 + 128.0; b = (b - 128.0) * 1.02 + 128.0;
                art.R[i] = ToByte(r); art.G[i] = ToByte(g); art.B[i] = ToByte(b);
            }
            return art;
        }

        public static PixelArt MakeCoverArt(Bitmap bmp, int size) { return MakeCoverArt(bmp, size, size); }
        // ---------- квадратная текстура (например, 256x256 для стиля "пиксель-арт") ----------
        public static PixelArt MakePixelArt(Bitmap bmp, int size, int paletteCount) {
            return MakePixelArtCore(bmp, size, size, paletteCount);
        }

        // ---------- прямоугольная текстура (например, 128x170 для 3D-обложки) ----------
        public static PixelArt MakePixelArtRect(Bitmap bmp, int width, int height, int paletteCount) {
            return MakePixelArtCore(bmp, width, height, paletteCount);
        }

        // Уменьшение с заполнением кадра (центр, пропорции сохраняются) + резкость + палитра (медианное разрезание) + дизеринг.
        private static PixelArt MakePixelArtCore(Bitmap bmp, int dw, int dh, int paletteCount) {
            if (dw < 4) dw = 4;
            if (dh < 4) dh = 4;
            if (paletteCount < 2) paletteCount = 2;
            int sw, sh;
            int[] src = LoadPixels(bmp, out sw, out sh);
            int rx = 0, ry = 0, rw = sw, rh = sh;
            double targetAspect = (double)dw / dh;
            double srcAspect = (double)sw / sh;
            if (srcAspect > targetAspect + 1e-6) {
                rw = (int)Math.Round(sh * targetAspect); if (rw < 1) rw = 1; if (rw > sw) rw = sw;
                rx = (sw - rw) / 2;
            } else if (srcAspect < targetAspect - 1e-6) {
                rh = (int)Math.Round(sw / targetAspect); if (rh < 1) rh = 1; if (rh > sh) rh = sh;
                ry = (sh - rh) / 2;
            }
            double[] small = DownsampleRegion(src, sw, sh, rx, ry, rw, rh, dw, dh);
            int n = dw * dh;
            // лёгкое повышение резкости (unsharp mask 3x3), чтобы мелкие детали не терялись при уменьшении
            double[] sharp = new double[n * 3];
            for (int y = 0; y < dh; y++) {
                for (int x = 0; x < dw; x++) {
                    int o = (y * dw + x) * 3;
                    for (int ch = 0; ch < 3; ch++) {
                        double sum = 0; int cnt = 0;
                        for (int dy = -1; dy <= 1; dy++) {
                            int yy = y + dy; if (yy < 0) yy = 0; if (yy >= dh) yy = dh - 1;
                            for (int dx = -1; dx <= 1; dx++) {
                                int xx = x + dx; if (xx < 0) xx = 0; if (xx >= dw) xx = dw - 1;
                                sum += small[(yy * dw + xx) * 3 + ch]; cnt++;
                            }
                        }
                        double v = small[o + ch];
                        double blur = sum / cnt;
                        double sv = v + 0.55 * (v - blur);
                        if (sv < 0) sv = 0; if (sv > 255) sv = 255;
                        sharp[o + ch] = sv;
                    }
                }
            }
            double[] fr = new double[n], fg = new double[n], fb = new double[n];
            for (int i = 0; i < n; i++) {
                double r = sharp[i * 3], g = sharp[i * 3 + 1], b = sharp[i * 3 + 2];
                BoostColor(ref r, ref g, ref b);
                fr[i] = r; fg[i] = g; fb[i] = b;
            }
            int[] order = new int[n];
            for (int i = 0; i < n; i++) order[i] = i;
            double[] keyOf = new double[n];
            List<int[]> boxes = new List<int[]>();
            boxes.Add(new int[] { 0, n });
            while (boxes.Count < paletteCount) {
                int best = -1; double bestScore = -1; int bestChan = 0;
                for (int bi = 0; bi < boxes.Count; bi++) {
                    int s = boxes[bi][0], e = boxes[bi][1];
                    if (e - s < 2) continue;
                    double mnR = 255, mxR = 0, mnG = 255, mxG = 0, mnB = 255, mxB = 0;
                    for (int k = s; k < e; k++) {
                        int pi = order[k];
                        double r = fr[pi], g = fg[pi], b = fb[pi];
                        if (r < mnR) mnR = r; if (r > mxR) mxR = r;
                        if (g < mnG) mnG = g; if (g > mxG) mxG = g;
                        if (b < mnB) mnB = b; if (b > mxB) mxB = b;
                    }
                    double rr = mxR - mnR, gr = mxG - mnG, br = mxB - mnB;
                    double score = Math.Max(rr, Math.Max(gr, br)) + 0.25 * (rr + gr + br);
                    if (score > bestScore) {
                        bestScore = score; best = bi;
                        bestChan = (rr >= gr && rr >= br) ? 0 : (gr >= br ? 1 : 2);
                    }
                }
                if (best < 0 || bestScore <= 0.0) break;
                int bs = boxes[best][0], be = boxes[best][1];
                double[] chanArr = bestChan == 0 ? fr : (bestChan == 1 ? fg : fb);
                for (int k = bs; k < be; k++) keyOf[k] = chanArr[order[k]];
                Array.Sort(keyOf, order, bs, be - bs);
                int mid = bs + (be - bs) / 2;
                boxes[best] = new int[] { bs, mid };
                boxes.Add(new int[] { mid, be });
            }
            int pc = boxes.Count;
            double[] pr = new double[pc], pg = new double[pc], pb = new double[pc];
            for (int bi = 0; bi < pc; bi++) {
                int s = boxes[bi][0], e = boxes[bi][1];
                double sr = 0, sg = 0, sb = 0;
                for (int k = s; k < e; k++) { int pi = order[k]; sr += fr[pi]; sg += fg[pi]; sb += fb[pi]; }
                double cnt = Math.Max(1, e - s);
                pr[bi] = sr / cnt; pg[bi] = sg / cnt; pb[bi] = sb / cnt;
            }
            int[] bayer = new int[] {
                 0,  8,  2, 10,
                12,  4, 14,  6,
                 3, 11,  1,  9,
                15,  7, 13,  5
            };
            PixelArt art = new PixelArt();
            art.Width = dw; art.Height = dh; art.Size = dw;
            art.R = new byte[n]; art.G = new byte[n]; art.B = new byte[n];
            const double spread = 6.0;
            for (int y = 0; y < dh; y++) {
                for (int x = 0; x < dw; x++) {
                    int i = y * dw + x;
                    double off = ((bayer[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0 - 0.5) * spread;
                    double r = fr[i] + off, g = fg[i] + off * 0.9, b = fb[i] + off * 1.1;
                    int bestIdx = 0; double bestD = double.MaxValue;
                    for (int pi = 0; pi < pc; pi++) {
                        double dr = r - pr[pi], dg = g - pg[pi], db = b - pb[pi];
                        double d = dr * dr * 0.9 + dg * dg * 1.2 + db * db * 0.8;
                        if (d < bestD) { bestD = d; bestIdx = pi; }
                    }
                    art.R[i] = ToByte(pr[bestIdx]); art.G[i] = ToByte(pg[bestIdx]); art.B[i] = ToByte(pb[bestIdx]);
                }
            }
            return art;
        }

        private static void UnsharpOutputBytes(byte[] r, byte[] g, byte[] b, int W, int H, int rx, int ry, int rw, int rh, double amount) {
            // Повышение резкости готовой картинки на экране (в пределах области rw x rh), чтобы края были чёткими.
            if (rw < 2 || rh < 2) return;
            byte[] sr = (byte[])r.Clone(), sg = (byte[])g.Clone(), sb = (byte[])b.Clone();
            for (int y = ry; y < ry + rh; y++) {
                for (int x = rx; x < rx + rw; x++) {
                    int i = y * W + x;
                    double ar = 0, ag = 0, ab = 0, wsum = 0;
                    for (int dy = -1; dy <= 1; dy++) {
                        int yy = y + dy; if (yy < ry) yy = ry; if (yy >= ry + rh) yy = ry + rh - 1;
                        int wy = (dy == 0) ? 2 : 1;
                        for (int dx = -1; dx <= 1; dx++) {
                            int xx = x + dx; if (xx < rx) xx = rx; if (xx >= rx + rw) xx = rx + rw - 1;
                            double w = wy * ((dx == 0) ? 2 : 1);
                            int j = yy * W + xx;
                            ar += sr[j] * w; ag += sg[j] * w; ab += sb[j] * w; wsum += w;
                        }
                    }
                    double vr = sr[i] + amount * (sr[i] - ar / wsum);
                    double vg = sg[i] + amount * (sg[i] - ag / wsum);
                    double vb = sb[i] + amount * (sb[i] - ab / wsum);
                    r[i] = ToByte(vr); g[i] = ToByte(vg); b[i] = ToByte(vb);
                }
            }
        }

        private static void UnsharpOutputDouble(double[] r, double[] g, double[] b, bool[] op, int W, int H, double amount) {
            // Повышение резкости готового кадра 3D-обложки (только по непрозрачным пикселям).
            double[] sr = (double[])r.Clone(), sg = (double[])g.Clone(), sb = (double[])b.Clone();
            for (int y = 0; y < H; y++) {
                for (int x = 0; x < W; x++) {
                    int i = y * W + x;
                    if (!op[i]) continue;
                    double ar = 0, ag = 0, ab = 0, wsum = 0;
                    for (int dy = -1; dy <= 1; dy++) {
                        int yy = y + dy; if (yy < 0) yy = 0; if (yy >= H) yy = H - 1;
                        int wy = (dy == 0) ? 2 : 1;
                        for (int dx = -1; dx <= 1; dx++) {
                            int xx = x + dx; if (xx < 0) xx = 0; if (xx >= W) xx = W - 1;
                            int j = yy * W + xx;
                            if (!op[j]) continue;
                            double w = wy * ((dx == 0) ? 2 : 1);
                            ar += sr[j] * w; ag += sg[j] * w; ab += sb[j] * w; wsum += w;
                        }
                    }
                    if (wsum <= 0) continue;
                    double vr = sr[i] + amount * (sr[i] - ar / wsum);
                    double vg = sg[i] + amount * (sg[i] - ag / wsum);
                    double vb = sb[i] + amount * (sb[i] - ab / wsum);
                    if (vr < 0) vr = 0; if (vr > 255) vr = 255;
                    if (vg < 0) vg = 0; if (vg > 255) vg = 255;
                    if (vb < 0) vb = 0; if (vb > 255) vb = 255;
                    r[i] = vr; g[i] = vg; b[i] = vb;
                }
            }
        }
        private static string[] RowsFromRgb(byte[] rr, byte[] gg, byte[] bb, int W, int H) {
            int PH = H * 2;
            string[] rows = new string[H];
            StringBuilder sb = new StringBuilder(W * 48);
            for (int cy = 0; cy < H; cy++) {
                sb.Length = 0;
                int y0 = cy * 2, y1 = cy * 2 + 1;
                for (int cx = 0; cx < W; cx++) {
                    int it = y0 * W + cx, ib = y1 * W + cx;
                    sb.Append(ESC).Append("[38;2;").Append(rr[it]).Append(';').Append(gg[it]).Append(';').Append(bb[it]).Append('m');
                    sb.Append(ESC).Append("[48;2;").Append(rr[ib]).Append(';').Append(gg[ib]).Append(';').Append(bb[ib]).Append('m');
                    sb.Append(HALF);
                }
                sb.Append(ESC).Append("[0m");
                rows[cy] = sb.ToString();
            }
            return rows;
        }

        // ---------- стиль "пиксель-арт": текстура 256x256, вписанная в квадрат блока ----------
        public static string[] RenderPixel(PixelArt art, int W, int H) {
            int PH = H * 2;
            byte[] rr = new byte[W * PH], gg = new byte[W * PH], bb = new byte[W * PH];
            for (int y = 0; y < PH; y++) {
                double t = y / (double)Math.Max(1, PH - 1);
                int bgR = (int)Math.Round(9 - 5 * t), bgG = (int)Math.Round(9 - 5 * t), bgB = (int)Math.Round(19 - 9 * t);
                for (int x = 0; x < W; x++) {
                    int o = y * W + x;
                    rr[o] = (byte)bgR; gg[o] = (byte)bgG; bb[o] = (byte)bgB;
                }
            }
            int S = Math.Min(W, PH);
            int x0 = (W - S) / 2, y0 = (PH - S) / 2;
            int aw = art.Width, ah = art.Height;
            for (int y = 0; y < S; y++) {
                int sy0 = y * ah / S; int sy1 = (y + 1) * ah / S; if (sy1 <= sy0) sy1 = sy0 + 1; if (sy1 > ah) sy1 = ah;
                for (int x = 0; x < S; x++) {
                    int sx0 = x * aw / S; int sx1 = (x + 1) * aw / S; if (sx1 <= sx0) sx1 = sx0 + 1; if (sx1 > aw) sx1 = aw;
                    int sr = 0, sg = 0, sb = 0, cnt = 0;
                    for (int yy = sy0; yy < sy1; yy++) {
                        int row = yy * aw;
                        for (int xx = sx0; xx < sx1; xx++) {
                            int ai = row + xx;
                            sr += art.R[ai]; sg += art.G[ai]; sb += art.B[ai]; cnt++;
                        }
                    }
                    double r = (double)sr / cnt, g = (double)sg / cnt, b = (double)sb / cnt;
                    bool border = (x == 0 || y == 0 || x == S - 1 || y == S - 1);
                    if (border) { r = r * 0.62 + 16; g = g * 0.62 + 16; b = b * 0.62 + 38; }
                    int o = (y0 + y) * W + (x0 + x);
                    rr[o] = ToByte(r); gg[o] = ToByte(g); bb[o] = ToByte(b);
                }
            }
            UnsharpOutputBytes(rr, gg, bb, W, PH, x0, y0, S, S, 0.60);
            return RowsFromRgb(rr, gg, bb, W, H);
        }

        private static void FillRect(double[] cr, double[] cg, double[] cb, bool[] op, int W, int PH, int x, int y, int w, int h, double r, double g, double b) {
            for (int yy = y; yy < y + h; yy++) {
                if (yy < 0 || yy >= PH) continue;
                for (int xx = x; xx < x + w; xx++) {
                    if (xx < 0 || xx >= W) continue;
                    int o = yy * W + xx;
                    cr[o] = r; cg[o] = g; cb[o] = b; op[o] = true;
                }
            }
        }

        private static string[] RowsFromSlab(double[] cr, double[] cg, double[] cb, bool[] op, int W, int H) {
            int PH = H * 2;
            string[] rows = new string[H];
            StringBuilder sb = new StringBuilder(W * 52);
            for (int cy = 0; cy < H; cy++) {
                sb.Length = 0;
                int y0 = cy * 2, y1 = cy * 2 + 1;
                for (int cx = 0; cx < W; cx++) {
                    int it = y0 * W + cx, ib = y1 * W + cx;
                    bool ot = op[it], ob = op[ib];
                    if (!ot && !ob) {
                        sb.Append(ESC).Append("[0m ");
                    } else if (ot && !ob) {
                        sb.Append(ESC).Append("[38;2;").Append(ToByte(cr[it])).Append(';').Append(ToByte(cg[it])).Append(';').Append(ToByte(cb[it])).Append('m').Append(ESC).Append("[49m").Append(HALF);
                    } else if (!ot && ob) {
                        sb.Append(ESC).Append("[38;2;").Append(ToByte(cr[ib])).Append(';').Append(ToByte(cg[ib])).Append(';').Append(ToByte(cb[ib])).Append('m').Append(ESC).Append("[49m").Append(LOWER);
                    } else {
                        sb.Append(ESC).Append("[38;2;").Append(ToByte(cr[it])).Append(';').Append(ToByte(cg[it])).Append(';').Append(ToByte(cb[it])).Append('m');
                        sb.Append(ESC).Append("[48;2;").Append(ToByte(cr[ib])).Append(';').Append(ToByte(cg[ib])).Append(';').Append(ToByte(cb[ib])).Append('m').Append(HALF);
                    }
                }
                sb.Append(ESC).Append("[0m");
                rows[cy] = sb.ToString();
            }
            return rows;
        }

        // ---------- стиль "ASCII": обложка из цветных символов (текстура 160x160) ----------
        public static string[] RenderAscii(PixelArt art, int W, int H) {
            int aw = art.Width, ah = art.Height;
            int n = W * H;
            double[] ar = new double[n], ag = new double[n], ab = new double[n], lum = new double[n];
            for (int cy = 0; cy < H; cy++) {
                int sy0 = cy * ah / H; int sy1 = (cy + 1) * ah / H; if (sy1 <= sy0) sy1 = sy0 + 1; if (sy1 > ah) sy1 = ah;
                for (int cx = 0; cx < W; cx++) {
                    int sx0 = cx * aw / W; int sx1 = (cx + 1) * aw / W; if (sx1 <= sx0) sx1 = sx0 + 1; if (sx1 > aw) sx1 = aw;
                    int sR = 0, sG = 0, sB = 0, cnt = 0;
                    for (int yy = sy0; yy < sy1; yy++) {
                        int row = yy * aw;
                        for (int xx = sx0; xx < sx1; xx++) { int ai = row + xx; sR += art.R[ai]; sG += art.G[ai]; sB += art.B[ai]; cnt++; }
                    }
                    int i = cy * W + cx;
                    ar[i] = (double)sR / cnt; ag[i] = (double)sG / cnt; ab[i] = (double)sB / cnt;
                    lum[i] = 0.299 * ar[i] + 0.587 * ag[i] + 0.114 * ab[i];
                }
            }
            double[] sorted = (double[])lum.Clone();
            Array.Sort(sorted);
            double lo = sorted[(int)(n * 0.05)], hi = sorted[Math.Min(n - 1, (int)(n * 0.95))];
            if (hi - lo < 24.0) { lo = 0; hi = 255; }
            string[] rows = new string[H];
            StringBuilder sb = new StringBuilder(W * 52);
            for (int cy = 0; cy < H; cy++) {
                sb.Length = 0;
                for (int cx = 0; cx < W; cx++) {
                    int i = cy * W + cx;
                    double r = ar[i], g = ag[i], b = ab[i];
                    double t = (lum[i] - lo) / (hi - lo);
                    if (t < 0) t = 0; if (t > 1) t = 1;
                    int gi = clampInt((int)Math.Round(t * (RAMP.Length - 1)), 0, RAMP.Length - 1);
                    int br = ToByte(r * 0.20 + 4), bg = ToByte(g * 0.20 + 4), bb = ToByte(b * 0.20 + 5);
                    int fr = ToByte(r * 0.92 + 54 + 38 * t), fg = ToByte(g * 0.92 + 54 + 38 * t), fb = ToByte(b * 0.92 + 54 + 38 * t);
                    sb.Append(ESC).Append("[38;2;").Append(fr).Append(';').Append(fg).Append(';').Append(fb).Append('m');
                    sb.Append(ESC).Append("[48;2;").Append(br).Append(';').Append(bg).Append(';').Append(bb).Append('m');
                    sb.Append(RAMP[gi]);
                }
                sb.Append(ESC).Append("[0m");
                rows[cy] = sb.ToString();
            }
            return rows;
        }
        // Эмблема-пластинка на задней стороне 3D-обложки (пиксельный винил в центре карточки).
        private static bool SampleBackEmblem(double ux, double uy, double Wf, double Hf, out double r, out double g, out double b) {
            r = 0; g = 0; b = 0;
            double dx = ux - Wf / 2.0, dy = uy - Hf / 2.0;
            double d = Math.Sqrt(dx * dx + dy * dy);
            double R = Math.Min(Wf, Hf) * 0.27;
            if (d > R) return false;
            if (d > R * 0.925) { r = 158; g = 154; b = 222; return true; }
            if (d > R * 0.80) {
                double band = Math.Floor(d / Math.Max(0.8, R * 0.045));
                bool light = (((int)band) & 1) == 0;
                r = light ? 74 : 52; g = light ? 71 : 49; b = light ? 128 : 96;
                double ang = Math.Atan2(dy, dx);
                double hl = Math.Cos(ang + 2.25);
                if (hl > 0.86) { r = 136; g = 132; b = 200; return true; }
                return true;
            }
            if (d > R * 0.66) { r = 136; g = 132; b = 200; return true; }
            if (d > R * 0.40) {
                if (d > R * 0.58 && d < R * 0.63) { r = 174; g = 170; b = 230; return true; }
                r = 204; g = 200; b = 246; return true;
            }
            if (d > R * 0.14) { r = 54; g = 52; b = 94; return true; }
            r = 10; g = 10; b = 20; return true;
        }
        private static readonly char[] QUAD = new char[] {
            ' ', '\u2598', '\u259D', '\u2580', '\u2596', '\u258C', '\u259E', '\u259B',
            '\u2597', '\u259A', '\u2590', '\u259C', '\u2584', '\u2599', '\u259F', '\u2588'
        };

        // Сборка строк из квадрантов 2x2 на знакоместо (▘▝▀▖▌▞▛▗▚▐▜▄▙▟█): в 2 раза больше пикселей по горизонтали,
        // чем у полублоков (▀▄) - вдвое больше пикселей на экране при том же размере обложки.
        private static string[] RowsFromQuadrants(double[] cr, double[] cg, double[] cb, bool[] op, int W, int H) {
            int IW = W * 2;
            string[] rows = new string[H];
            StringBuilder sb = new StringBuilder(W * 64);
            int[] idx = new int[4];
            double[] qr = new double[4], qg = new double[4], qb = new double[4];
            for (int cy = 0; cy < H; cy++) {
                sb.Length = 0;
                int y0 = cy * 2, y1 = cy * 2 + 1;
                for (int cx = 0; cx < W; cx++) {
                    int x0 = cx * 2, x1 = cx * 2 + 1;
                    idx[0] = y0 * IW + x0; idx[1] = y0 * IW + x1; idx[2] = y1 * IW + x0; idx[3] = y1 * IW + x1;
                    int mask = 0; double sr = 0, sg = 0, sbv = 0; int cnt = 0;
                    for (int q = 0; q < 4; q++) {
                        int i = idx[q];
                        if (op[i]) { mask |= (1 << q); sr += cr[i]; sg += cg[i]; sbv += cb[i]; cnt++; qr[q] = cr[i]; qg[q] = cg[i]; qb[q] = cb[i]; }
                    }
                    if (cnt == 0) { sb.Append(ESC).Append("[0m "); continue; }
                    if (cnt < 4) {
                        // край плитки: один цвет (среднее непрозрачных квадрантов), форма из квадрантов, фон прозрачный
                        sb.Append(ESC).Append("[38;2;").Append(ToByte(sr / cnt)).Append(';').Append(ToByte(sg / cnt)).Append(';').Append(ToByte(sbv / cnt)).Append('m').Append(ESC).Append("[49m");
                        sb.Append(QUAD[mask]);
                        continue;
                    }
                    // полностью непрозрачная ячейка: два цвета (фон + символ) - два кластера квадрантов
                    double mr = sr * 0.25, mg = sg * 0.25, mb = sbv * 0.25;
                    int seed = 0; double bestD = -1.0;
                    for (int q = 0; q < 4; q++) {
                        double dr = qr[q] - mr, dg = qg[q] - mg, db = qb[q] - mb;
                        double d = dr * dr + dg * dg + db * db;
                        if (d > bestD) { bestD = d; seed = q; }
                    }
                    if (bestD < 9.0) {
                        sb.Append(ESC).Append("[38;2;").Append(ToByte(mr)).Append(';').Append(ToByte(mg)).Append(';').Append(ToByte(mb)).Append('m').Append(ESC).Append("[49m").Append(QUAD[15]);
                        continue;
                    }
                    double ar = qr[seed], ag = qg[seed], ab = qb[seed];
                    double br = (sr - ar) / 3.0, bg = (sg - ag) / 3.0, bb = (sbv - ab) / 3.0;
                    int ma = 0;
                    for (int it = 0; it < 2; it++) {
                        ma = 0; double asr = 0, asg = 0, asb = 0, bsr = 0, bsg = 0, bsb = 0; int acn = 0, bcn = 0;
                        for (int q = 0; q < 4; q++) {
                            double da = (qr[q]-ar)*(qr[q]-ar) + (qg[q]-ag)*(qg[q]-ag) + (qb[q]-ab)*(qb[q]-ab);
                            double db = (qr[q]-br)*(qr[q]-br) + (qg[q]-bg)*(qg[q]-bg) + (qb[q]-bb)*(qb[q]-bb);
                            if (da <= db) { ma |= (1 << q); asr += qr[q]; asg += qg[q]; asb += qb[q]; acn++; }
                            else { bsr += qr[q]; bsg += qg[q]; bsb += qb[q]; bcn++; }
                        }
                        if (acn == 0 || bcn == 0) break;
                        ar = asr / acn; ag = asg / acn; ab = asb / acn;
                        br = bsr / bcn; bg = bsg / bcn; bb = bsb / bcn;
                    }
                    if (ma == 0 || ma == 15) {
                        sb.Append(ESC).Append("[38;2;").Append(ToByte(mr)).Append(';').Append(ToByte(mg)).Append(';').Append(ToByte(mb)).Append('m').Append(ESC).Append("[49m").Append(QUAD[15]);
                        continue;
                    }
                    sb.Append(ESC).Append("[38;2;").Append(ToByte(ar)).Append(';').Append(ToByte(ag)).Append(';').Append(ToByte(ab)).Append('m');
                    sb.Append(ESC).Append("[48;2;").Append(ToByte(br)).Append(';').Append(ToByte(bg)).Append(';').Append(ToByte(bb)).Append('m');
                    sb.Append(QUAD[ma]);
                }
                sb.Append(ESC).Append("[0m");
                rows[cy] = sb.ToString();
            }
            return rows;
        }

        // ---------- стиль "3D-обложка": вращающаяся квадратная карточка с обложкой и видимой толщиной ----------
        // Безопасный вариант: только полублоки ▀ ▄ █ (есть в CP437, Consolas, Lucida Console и растровом шрифте) -
        // 2 пикселя по вертикали на знакоместо, ничего не превращается в "?".
        public static string[] RenderSlab(PixelArt art, int W, int H, int angleStep, int steps) {
            if (steps < 4) steps = 48;
            int PH = H * 2;
            double[] cr = new double[W * PH], cg = new double[W * PH], cb = new double[W * PH];
            bool[] op = new bool[W * PH];
            double cx = W / 2.0, cy = PH / 2.0;
            double S = Math.Min(W, PH);
            int st = ((angleStep % steps) + steps) % steps;
            double theta = st * (2.0 * Math.PI / steps);
            double c = Math.Cos(theta), s = Math.Sin(theta);
            double ac = Math.Abs(c), asn = Math.Abs(s);
            double Hf = S * 0.94;
            // 3D-обложка чуть уже квадрата: портретная карточка (0.88 ширины от высоты), обложка вписывается
            // по высоте с небольшим центральным кадрированием по бокам (без искажения пропорций).
            double texAspect = art.Width / (double)art.Height;
            double Wf = Hf * 0.88;
            double slabSrcX0 = 0.5 * (1.0 - Wf / (Hf * texAspect));
            double slabSrcXW = Wf / (Hf * texAspect);
            double D = Math.Max(S * 0.09, 2.0);
            double fw = Wf * ac, strip = D * asn;
            double tw = fw + strip;
            double xL = cx - tw / 2.0;
            double yT = cy - Hf / 2.0, yB = cy + Hf / 2.0;
            int aw = art.Width, ah = art.Height;
            int py0 = Math.Max(0, (int)Math.Floor(yT)), py1 = Math.Min(PH - 1, (int)Math.Ceiling(yB) - 1);
            int px0 = Math.Max(0, (int)Math.Floor(xL)), px1 = Math.Min(W - 1, (int)Math.Ceiling(xL + tw) - 1);
            bool stripLeft = (s >= 0);
            for (int y = py0; y <= py1; y++) {
                double yc = y + 0.5;
                if (yc < yT || yc >= yB) continue;
                double v0 = (y - yT) / Hf, v1 = (y + 1.0 - yT) / Hf;
                if (v0 < 0) v0 = 0; if (v1 > 1) v1 = 1;
                int sy0 = clampInt((int)Math.Floor(v0 * ah), 0, ah - 1);
                int sy1 = clampInt((int)Math.Ceiling(v1 * ah), sy0 + 1, ah);
                for (int x = px0; x <= px1; x++) {
                    double rel = (x + 0.5) - xL;
                    if (rel < 0 || rel >= tw) continue;
                    int o = y * W + x;
                    double face0 = stripLeft ? strip : 0.0;
                    double face1 = face0 + fw;
                    if (fw > 0.35 && rel >= face0 && rel < face1) {
                        double u0 = (rel - 0.5 - face0) / fw, u1 = (rel + 0.5 - face0) / fw;
                        if (u0 < 0) u0 = 0; if (u1 > 1) u1 = 1;
                        int sx0 = clampInt((int)Math.Floor((slabSrcX0 + u0 * slabSrcXW) * aw), 0, aw - 1);
                        int sx1 = clampInt((int)Math.Ceiling((slabSrcX0 + u1 * slabSrcXW) * aw), sx0 + 1, aw);
                        int sr = 0, sg = 0, sb = 0, cnt = 0;
                        for (int yy = sy0; yy < sy1; yy++) {
                            int row = yy * aw;
                            for (int xx = sx0; xx < sx1; xx++) {
                                int ai = row + xx; sr += art.R[ai]; sg += art.G[ai]; sb += art.B[ai]; cnt++;
                            }
                        }
                        double vv = (y + 0.5 - yT) / Hf; if (vv < 0) vv = 0; if (vv > 1) vv = 1;
                        double br0 = (double)sr / cnt, bg0 = (double)sg / cnt, bb0 = (double)sb / cnt;
                        double shade = 0.72 + 0.28 * ac;
                        double r0, g0, b0;
                        if (c >= 0) {
                            r0 = br0 * shade; g0 = bg0 * shade; b0 = bb0 * shade;
                        } else {
                            double sh2 = shade * 0.90;
                            r0 = br0 * sh2 * 0.58; g0 = bg0 * sh2 * 0.62; b0 = bb0 * sh2 * 0.78;
                            double ux = ((rel - face0) / fw) * Wf, uy = vv * Hf;
                            double ed = Math.Min(Math.Min(ux, Wf - ux), Math.Min(uy, Hf - uy));
                            if (ed < 1.4) {
                                r0 = 124 * shade; g0 = 120 * shade; b0 = 186 * shade;
                            }
                        }
                        if (strip > 0.35) {
                            double edgeDist = stripLeft ? (rel - strip) : (fw - rel);
                            if (edgeDist >= 0 && edgeDist < 1.0) { r0 += 24; g0 += 24; b0 += 32; }
                        }
                        cr[o] = r0; cg[o] = g0; cb[o] = b0; op[o] = true;
                    } else if (strip > 0.05 && rel >= (stripLeft ? 0.0 : fw) && rel < (stripLeft ? strip : tw)) {
                        double kk = (rel - (stripLeft ? 0.0 : fw)) / strip;
                        double toward = stripLeft ? kk : (1.0 - kk);
                        double lum = 0.72 + 0.28 * toward;
                        if (kk < 0.34) lum *= 0.86;
                        double vv = 0.94 + 0.08 * (1.0 - (yc - yT) / Hf);
                        cr[o] = 196 * lum * vv; cg[o] = 192 * lum * vv; cb[o] = 240 * lum * vv; op[o] = true;
                    }
                }
            }
            UnsharpOutputDouble(cr, cg, cb, op, W, PH, 0.60);
            return RowsFromSlab(cr, cg, cb, op, W, H);
        }

        // ---------- стиль "3D-обложка" (улучшенный): квадранты 2x2 на знакоместо (в 2 раза больше пикселей) ----------
        // Требует шрифт с глифами квадрантов (▖▗▘▙▚▛▜▝▞▟); включается переменной RADIO_QUAD_BLOCKS=1, текстура 1024x1024.
        public static string[] RenderSlabHiRes(PixelArt art, int W, int H, int angleStep, int steps) {
            if (steps < 4) steps = 48;
            int PH = H * 2;
            int IW = W * 2;
            double[] cr = new double[IW * PH], cg = new double[IW * PH], cb = new double[IW * PH];
            bool[] op = new bool[IW * PH];
            double cx = W / 2.0, cy = PH / 2.0;
            double S = Math.Min(W, PH);
            int st = ((angleStep % steps) + steps) % steps;
            double theta = st * (2.0 * Math.PI / steps);
            double c = Math.Cos(theta), s = Math.Sin(theta);
            double ac = Math.Abs(c), asn = Math.Abs(s);
            double Hf = S * 0.94;
            // 3D-обложка чуть уже квадрата: портретная карточка (0.88 ширины от высоты), обложка вписывается
            // по высоте с небольшим центральным кадрированием по бокам (без искажения пропорций).
            double texAspect = art.Width / (double)art.Height;
            double Wf = Hf * 0.88;
            double slabSrcX0 = 0.5 * (1.0 - Wf / (Hf * texAspect));
            double slabSrcXW = Wf / (Hf * texAspect);
            double D = Math.Max(S * 0.09, 2.0);
            double fw = Wf * ac, strip = D * asn;
            double tw = fw + strip;
            double xL = cx - tw / 2.0;
            double yT = cy - Hf / 2.0, yB = cy + Hf / 2.0;
            int aw = art.Width, ah = art.Height;
            int py0 = Math.Max(0, (int)Math.Floor(yT)), py1 = Math.Min(PH - 1, (int)Math.Ceiling(yB) - 1);
            int ix0 = Math.Max(0, (int)Math.Floor(xL * 2.0)), ix1 = Math.Min(IW - 1, (int)Math.Ceiling((xL + tw) * 2.0) - 1);
            bool stripLeft = (s >= 0);
            for (int y = py0; y <= py1; y++) {
                double yc = y + 0.5;
                if (yc < yT || yc >= yB) continue;
                double v0 = (y - yT) / Hf, v1 = (y + 1.0 - yT) / Hf;
                if (v0 < 0) v0 = 0; if (v1 > 1) v1 = 1;
                int sy0 = clampInt((int)Math.Floor(v0 * ah), 0, ah - 1);
                int sy1 = clampInt((int)Math.Ceiling(v1 * ah), sy0 + 1, ah);
                for (int x = ix0; x <= ix1; x++) {
                    double X = (x + 0.5) * 0.5;
                    double rel = X - xL;
                    if (rel < 0 || rel >= tw) continue;
                    int o = y * IW + x;
                    double face0 = stripLeft ? strip : 0.0;
                    double face1 = face0 + fw;
                    if (fw > 0.35 && rel >= face0 && rel < face1) {
                        double u0 = (rel - 0.25 - face0) / fw, u1 = (rel + 0.25 - face0) / fw;
                        if (u0 < 0) u0 = 0; if (u1 > 1) u1 = 1;
                        int sx0 = clampInt((int)Math.Floor((slabSrcX0 + u0 * slabSrcXW) * aw), 0, aw - 1);
                        int sx1 = clampInt((int)Math.Ceiling((slabSrcX0 + u1 * slabSrcXW) * aw), sx0 + 1, aw);
                        int sr = 0, sg = 0, sb = 0, cnt = 0;
                        for (int yy = sy0; yy < sy1; yy++) {
                            int row = yy * aw;
                            for (int xx = sx1 - 1; xx >= sx0; xx--) {
                                int ai = row + xx; sr += art.R[ai]; sg += art.G[ai]; sb += art.B[ai]; cnt++;
                            }
                        }
                        double vv = (yc - yT) / Hf; if (vv < 0) vv = 0; if (vv > 1) vv = 1;
                        double br0 = (double)sr / cnt, bg0 = (double)sg / cnt, bb0 = (double)sb / cnt;
                        double shade = 0.72 + 0.28 * ac;
                        double r0, g0, b0;
                        if (c >= 0) {
                            r0 = br0 * shade; g0 = bg0 * shade; b0 = bb0 * shade;
                        } else {
                            double sh2 = shade * 0.90;
                            r0 = br0 * sh2 * 0.58; g0 = bg0 * sh2 * 0.62; b0 = bb0 * sh2 * 0.78;
                            double ux = ((rel - face0) / fw) * Wf, uy = vv * Hf;
                            double ed = Math.Min(Math.Min(ux, Wf - ux), Math.Min(uy, Hf - uy));
                            if (ed < 1.4) {
                                r0 = 124 * shade; g0 = 120 * shade; b0 = 186 * shade;
                            }
                        }
                        if (strip > 0.35) {
                            double edgeDist = stripLeft ? (rel - strip) : (fw - rel);
                            if (edgeDist >= 0 && edgeDist < 1.0) { r0 += 24; g0 += 24; b0 += 32; }
                        }
                        cr[o] = r0; cg[o] = g0; cb[o] = b0; op[o] = true;
                    } else if (strip > 0.05 && rel >= (stripLeft ? 0.0 : fw) && rel < (stripLeft ? strip : tw)) {
                        double kk = (rel - (stripLeft ? 0.0 : fw)) / strip;
                        double toward = stripLeft ? kk : (1.0 - kk);
                        double lum = 0.72 + 0.28 * toward;
                        if (kk < 0.34) lum *= 0.86;
                        double vv = 0.94 + 0.08 * (1.0 - (yc - yT) / Hf);
                        cr[o] = 196 * lum * vv; cg[o] = 192 * lum * vv; cb[o] = 240 * lum * vv; op[o] = true;
                    }
                }
            }
            UnsharpOutputDouble(cr, cg, cb, op, IW, PH, 0.60);
            return RowsFromQuadrants(cr, cg, cb, op, W, H);
        }

        // ---------- максимальное разрешение: шрифт Брайля 2x4 точки на знакоместо (128x128 пикселей в блоке 64x32 и больше) ----------
        private static readonly int[] BRAILLE_BIT = new int[] { 0, 3, 1, 4, 2, 5, 6, 7 };

        // Сборка строк из точек Брайля (U+2800 + маска). Ровные ячейки - сплошной блок █, контрастные - две группы точек
        // (яркие точки цветом символа, тёмные - фоном ячейки), на краю плитки фон прозрачный.
        private static string[] RowsFromBraille(double[] cr, double[] cg, double[] cb, bool[] op, int W, int H) {
            int IW = W * 2;
            string[] rows = new string[H];
            StringBuilder sb = new StringBuilder(W * 72);
            double[] lum = new double[8], pr = new double[8], pg = new double[8], pb = new double[8];
            for (int cy = 0; cy < H; cy++) {
                sb.Length = 0;
                for (int cx = 0; cx < W; cx++) {
                    int opaqueMask = 0; int cnt = 0;
                    double sumR = 0, sumG = 0, sumB = 0;
                    double maxL = -1.0, minL = 400.0;
                    for (int qy = 0; qy < 4; qy++) {
                        int rowBase = (cy * 4 + qy) * IW + cx * 2;
                        for (int qx = 0; qx < 2; qx++) {
                            int q = qy * 2 + qx;
                            int idx = rowBase + qx;
                            if (op[idx]) {
                                opaqueMask |= (1 << BRAILLE_BIT[q]);
                                double r = cr[idx], g = cg[idx], b = cb[idx];
                                pr[q] = r; pg[q] = g; pb[q] = b;
                                sumR += r; sumG += g; sumB += b; cnt++;
                                double l = 0.299 * r + 0.587 * g + 0.114 * b;
                                lum[q] = l; if (l > maxL) maxL = l; if (l < minL) minL = l;
                            }
                        }
                    }
                    if (cnt == 0) { sb.Append(ESC).Append("[0m "); continue; }
                    if (cnt < 8) {
                        // край плитки: рисуем только непрозрачные точки, фон прозрачный
                        sb.Append(ESC).Append("[38;2;").Append(ToByte(sumR / cnt)).Append(';').Append(ToByte(sumG / cnt)).Append(';').Append(ToByte(sumB / cnt)).Append('m');
                        sb.Append(ESC).Append("[49m").Append((char)(0x2800 + opaqueMask));
                        continue;
                    }
                    double mr = sumR / 8.0, mg = sumG / 8.0, mb = sumB / 8.0;
                    if (maxL - minL < 14.0) {
                        // ровный участок: сплошной цвет ячейки (без «точечных» промежутков)
                        sb.Append(ESC).Append("[38;2;").Append(ToByte(mr)).Append(';').Append(ToByte(mg)).Append(';').Append(ToByte(mb)).Append('m');
                        sb.Append(ESC).Append("[49m").Append((char)0x2588);
                        continue;
                    }
                    double meanL = (maxL + minL) * 0.5;
                    int onMask = 0; double onR = 0, onG = 0, onB = 0; int onN = 0; double offR = 0, offG = 0, offB = 0; int offN = 0;
                    for (int q = 0; q < 8; q++) {
                        if (lum[q] >= meanL) { onMask |= (1 << BRAILLE_BIT[q]); onR += pr[q]; onG += pg[q]; onB += pb[q]; onN++; }
                        else { offR += pr[q]; offG += pg[q]; offB += pb[q]; offN++; }
                    }
                    if (onN == 0 || offN == 0) {
                        sb.Append(ESC).Append("[38;2;").Append(ToByte(mr)).Append(';').Append(ToByte(mg)).Append(';').Append(ToByte(mb)).Append('m');
                        sb.Append(ESC).Append("[49m").Append((char)0x2588);
                        continue;
                    }
                    sb.Append(ESC).Append("[38;2;").Append(ToByte(onR / onN)).Append(';').Append(ToByte(onG / onN)).Append(';').Append(ToByte(onB / onN)).Append('m');
                    sb.Append(ESC).Append("[48;2;").Append(ToByte(offR / offN)).Append(';').Append(ToByte(offG / offN)).Append(';').Append(ToByte(offB / offN)).Append('m');
                    sb.Append((char)(0x2800 + onMask));
                }
                sb.Append(ESC).Append("[0m");
                rows[cy] = sb.ToString();
            }
            return rows;
        }

        // Стиль "пиксель-арт" в максимальном разрешении: 2x4 точки Брайля на знакоместо (128x128 пикселей в блоке 64x32).
        public static string[] RenderPixelBraille(PixelArt art, int W, int H) {
            int IW = W * 2, PH = H * 4;
            double[] cr = new double[IW * PH], cg = new double[IW * PH], cb = new double[IW * PH];
            bool[] op = new bool[IW * PH];
            for (int y = 0; y < PH; y++) {
                double t = y / (double)Math.Max(1, PH - 1);
                double bgR = 9 - 5 * t, bgG = 9 - 5 * t, bgB = 19 - 9 * t;
                for (int x = 0; x < IW; x++) { int o = y * IW + x; cr[o] = bgR; cg[o] = bgG; cb[o] = bgB; op[o] = true; }
            }
            int S = Math.Min(IW, PH);
            int x0 = (IW - S) / 2, y0 = (PH - S) / 2;
            int aw = art.Width, ah = art.Height;
            for (int y = 0; y < S; y++) {
                int sy0 = y * ah / S; int sy1 = (y + 1) * ah / S; if (sy1 <= sy0) sy1 = sy0 + 1; if (sy1 > ah) sy1 = ah;
                for (int x = 0; x < S; x++) {
                    int sx0 = x * aw / S; int sx1 = (x + 1) * aw / S; if (sx1 <= sx0) sx1 = sx0 + 1; if (sx1 > aw) sx1 = aw;
                    int sr = 0, sg = 0, sb = 0, cnt = 0;
                    for (int yy = sy0; yy < sy1; yy++) {
                        int row = yy * aw;
                        for (int xx = sx0; xx < sx1; xx++) { int ai = row + xx; sr += art.R[ai]; sg += art.G[ai]; sb += art.B[ai]; cnt++; }
                    }
                    double r = (double)sr / cnt, g = (double)sg / cnt, b = (double)sb / cnt;
                    bool border = (x == 0 || y == 0 || x == S - 1 || y == S - 1);
                    if (border) { r = r * 0.62 + 16; g = g * 0.62 + 16; b = b * 0.62 + 38; }
                    int o = (y0 + y) * IW + (x0 + x);
                    cr[o] = r; cg[o] = g; cb[o] = b;
                }
            }
            UnsharpOutputDouble(cr, cg, cb, op, IW, PH, 0.55);
            return RowsFromBraille(cr, cg, cb, op, W, H);
        }

        // Стиль "пиксель-арт" с квадрантами 2x2 на знакоместо (RADIO_COVER_MODE=quad): 128x64 пикселя в блоке 64x32.
        public static string[] RenderPixelQuad(PixelArt art, int W, int H) {
            int IW = W * 2, PH = H * 2;
            double[] cr = new double[IW * PH], cg = new double[IW * PH], cb = new double[IW * PH];
            bool[] op = new bool[IW * PH];
            for (int y = 0; y < PH; y++) {
                double t = y / (double)Math.Max(1, PH - 1);
                double bgR = 9 - 5 * t, bgG = 9 - 5 * t, bgB = 19 - 9 * t;
                for (int x = 0; x < IW; x++) { int o = y * IW + x; cr[o] = bgR; cg[o] = bgG; cb[o] = bgB; op[o] = true; }
            }
            int S = Math.Min(IW, PH);
            int x0 = (IW - S) / 2, y0 = (PH - S) / 2;
            int aw = art.Width, ah = art.Height;
            for (int y = 0; y < S; y++) {
                int sy0 = y * ah / S; int sy1 = (y + 1) * ah / S; if (sy1 <= sy0) sy1 = sy0 + 1; if (sy1 > ah) sy1 = ah;
                for (int x = 0; x < S; x++) {
                    int sx0 = x * aw / S; int sx1 = (x + 1) * aw / S; if (sx1 <= sx0) sx1 = sx0 + 1; if (sx1 > aw) sx1 = aw;
                    int sr = 0, sg = 0, sb = 0, cnt = 0;
                    for (int yy = sy0; yy < sy1; yy++) {
                        int row = yy * aw;
                        for (int xx = sx0; xx < sx1; xx++) { int ai = row + xx; sr += art.R[ai]; sg += art.G[ai]; sb += art.B[ai]; cnt++; }
                    }
                    double r = (double)sr / cnt, g = (double)sg / cnt, b = (double)sb / cnt;
                    bool border = (x == 0 || y == 0 || x == S - 1 || y == S - 1);
                    if (border) { r = r * 0.62 + 16; g = g * 0.62 + 16; b = b * 0.62 + 38; }
                    int o = (y0 + y) * IW + (x0 + x);
                    cr[o] = r; cg[o] = g; cb[o] = b;
                }
            }
            UnsharpOutputDouble(cr, cg, cb, op, IW, PH, 0.55);
            return RowsFromQuadrants(cr, cg, cb, op, W, H);
        }

        // 3D-обложка в максимальном разрешении: точки Брайля 2x4 на знакоместо (карточка ~120x120 пикселей в блоке 64x32).
        public static string[] RenderSlabBraille(PixelArt art, int W, int H, int angleStep, int steps) {
            if (steps < 4) steps = 48;
            int IW = W * 2, PH = H * 4;
            double[] cr = new double[IW * PH], cg = new double[IW * PH], cb = new double[IW * PH];
            bool[] op = new bool[IW * PH];
            double cx = IW / 2.0, cy = PH / 2.0;
            double S = Math.Min(IW, PH);
            int st = ((angleStep % steps) + steps) % steps;
            double theta = st * (2.0 * Math.PI / steps);
            double c = Math.Cos(theta), s = Math.Sin(theta);
            double ac = Math.Abs(c), asn = Math.Abs(s);
            double Hf = S * 0.94;
            // 3D-обложка чуть уже квадрата: портретная карточка (0.88 ширины от высоты), обложка вписывается
            // по высоте с небольшим центральным кадрированием по бокам (без искажения пропорций).
            double texAspect = art.Width / (double)art.Height;
            double Wf = Hf * 0.88;
            double slabSrcX0 = 0.5 * (1.0 - Wf / (Hf * texAspect));
            double slabSrcXW = Wf / (Hf * texAspect);
            double D = Math.Max(S * 0.09, 2.0);
            double fw = Wf * ac, strip = D * asn;
            double tw = fw + strip;
            double xL = cx - tw / 2.0;
            double yT = cy - Hf / 2.0, yB = cy + Hf / 2.0;
            int aw = art.Width, ah = art.Height;
            int py0 = Math.Max(0, (int)Math.Floor(yT)), py1 = Math.Min(PH - 1, (int)Math.Ceiling(yB) - 1);
            int px0 = Math.Max(0, (int)Math.Floor(xL)), px1 = Math.Min(IW - 1, (int)Math.Ceiling(xL + tw) - 1);
            bool stripLeft = (s >= 0);
            for (int y = py0; y <= py1; y++) {
                double yc = y + 0.5;
                if (yc < yT || yc >= yB) continue;
                double v0 = (y - yT) / Hf, v1 = (y + 1.0 - yT) / Hf;
                if (v0 < 0) v0 = 0; if (v1 > 1) v1 = 1;
                int sy0 = clampInt((int)Math.Floor(v0 * ah), 0, ah - 1);
                int sy1 = clampInt((int)Math.Ceiling(v1 * ah), sy0 + 1, ah);
                for (int x = px0; x <= px1; x++) {
                    double rel = (x + 0.5) - xL;
                    if (rel < 0 || rel >= tw) continue;
                    int o = y * IW + x;
                    double face0 = stripLeft ? strip : 0.0;
                    double face1 = face0 + fw;
                    if (fw > 0.35 && rel >= face0 && rel < face1) {
                        double u0 = (rel - 0.5 - face0) / fw, u1 = (rel + 0.5 - face0) / fw;
                        if (u0 < 0) u0 = 0; if (u1 > 1) u1 = 1;
                        int sx0 = clampInt((int)Math.Floor((slabSrcX0 + u0 * slabSrcXW) * aw), 0, aw - 1);
                        int sx1 = clampInt((int)Math.Ceiling((slabSrcX0 + u1 * slabSrcXW) * aw), sx0 + 1, aw);
                        int sr = 0, sg = 0, sb = 0, cnt = 0;
                        for (int yy = sy0; yy < sy1; yy++) {
                            int row = yy * aw;
                            for (int xx = sx0; xx < sx1; xx++) { int ai = row + xx; sr += art.R[ai]; sg += art.G[ai]; sb += art.B[ai]; cnt++; }
                        }
                        double vv = (yc - yT) / Hf; if (vv < 0) vv = 0; if (vv > 1) vv = 1;
                        double br0 = (double)sr / cnt, bg0 = (double)sg / cnt, bb0 = (double)sb / cnt;
                        double shade = 0.72 + 0.28 * ac;
                        double r0, g0, b0;
                        if (c >= 0) {
                            r0 = br0 * shade; g0 = bg0 * shade; b0 = bb0 * shade;
                        } else {
                            double sh2 = shade * 0.90;
                            r0 = br0 * sh2 * 0.58; g0 = bg0 * sh2 * 0.62; b0 = bb0 * sh2 * 0.78;
                            double ux = ((rel - face0) / fw) * Wf, uy = vv * Hf;
                            double ed = Math.Min(Math.Min(ux, Wf - ux), Math.Min(uy, Hf - uy));
                            if (ed < 1.4) {
                                r0 = 124 * shade; g0 = 120 * shade; b0 = 186 * shade;
                            }
                        }
                        if (strip > 0.35) {
                            double edgeDist = stripLeft ? (rel - strip) : (fw - rel);
                            if (edgeDist >= 0 && edgeDist < 1.0) { r0 += 24; g0 += 24; b0 += 32; }
                        }
                        cr[o] = r0; cg[o] = g0; cb[o] = b0; op[o] = true;
                    } else if (strip > 0.05 && rel >= (stripLeft ? 0.0 : fw) && rel < (stripLeft ? strip : tw)) {
                        double kk = (rel - (stripLeft ? 0.0 : fw)) / strip;
                        double toward = stripLeft ? kk : (1.0 - kk);
                        double lum = 0.72 + 0.28 * toward;
                        if (kk < 0.34) lum *= 0.86;
                        double vv = 0.94 + 0.08 * (1.0 - (yc - yT) / Hf);
                        cr[o] = 196 * lum * vv; cg[o] = 192 * lum * vv; cb[o] = 240 * lum * vv; op[o] = true;
                    }
                }
            }
            UnsharpOutputDouble(cr, cg, cb, op, IW, PH, 0.55);
            return RowsFromBraille(cr, cg, cb, op, W, H);
        }

        // ---------- HD-арт (Sixel): настоящие пиксельные обложки без символьной сетки ----------
        public sealed class SixelPalette {
            public int Count;
            public byte[] R, G, B;
            public ushort[] Lut;
        }
        private struct SixelBin { public int R, G, B, W; }

        // Адаптивная палитра (до 255 цветов) по текстуре обложки: медианное разрезание 5-битной гистограммы RGB + LUT.
        // Можно добавить фиксированные цвета (например, цвета корпуса кассеты) - они идут первыми и не смещаются.
        private static SixelPalette BuildSixelPaletteFromHist(int[] hist, int maxBoxes, List<byte[]> fixedColors) {
            List<SixelBin> bins = new List<SixelBin>(4096);
            for (int bi = 0; bi < 32768; bi++) {
                if (hist[bi] == 0) continue;
                SixelBin sb = new SixelBin();
                sb.R = (bi >> 10) & 31; sb.G = (bi >> 5) & 31; sb.B = bi & 31; sb.W = hist[bi];
                bins.Add(sb);
            }
            List<SixelBin[]> boxes = new List<SixelBin[]>();
            if (bins.Count > 0) boxes.Add(bins.ToArray());
            while (boxes.Count < maxBoxes) {
                int best = -1; double bestScore = 0; int bestCh = 0;
                for (int k = 0; k < boxes.Count; k++) {
                    SixelBin[] bx = boxes[k];
                    if (bx.Length < 2) continue;
                    int minR = 31, maxR = 0, minG = 31, maxG = 0, minB = 31, maxB = 0; long wt = 0;
                    for (int j = 0; j < bx.Length; j++) {
                        SixelBin b = bx[j];
                        if (b.R < minR) minR = b.R; if (b.R > maxR) maxR = b.R;
                        if (b.G < minG) minG = b.G; if (b.G > maxG) maxG = b.G;
                        if (b.B < minB) minB = b.B; if (b.B > maxB) maxB = b.B;
                        wt += b.W;
                    }
                    int rr = maxR - minR, rg = maxG - minG, rb = maxB - minB;
                    int mr = Math.Max(rr, Math.Max(rg, rb));
                    if (mr == 0) continue;
                    double score = mr * Math.Sqrt((double)wt);
                    if (score > bestScore) {
                        bestScore = score; best = k;
                        bestCh = (rr >= rg && rr >= rb) ? 0 : (rg >= rb ? 1 : 2);
                    }
                }
                if (best < 0) break;
                SixelBin[] box = boxes[best];
                int ch = bestCh;
                Array.Sort(box, (a, b) => ch == 0 ? a.R.CompareTo(b.R) : (ch == 1 ? a.G.CompareTo(b.G) : a.B.CompareTo(b.B)));
                long total = 0; for (int j = 0; j < box.Length; j++) total += box[j].W;
                long acc = 0; int cut = 1;
                for (int j = 0; j < box.Length - 1; j++) { acc += box[j].W; cut = j + 1; if (acc * 2 >= total) break; }
                if (cut < 1) cut = 1; if (cut > box.Length - 1) cut = box.Length - 1;
                SixelBin[] left = new SixelBin[cut], right = new SixelBin[box.Length - cut];
                Array.Copy(box, 0, left, 0, cut); Array.Copy(box, cut, right, 0, box.Length - cut);
                boxes[best] = left; boxes.Add(right);
            }
            int fixedN = (fixedColors == null) ? 0 : fixedColors.Count;
            int pc = fixedN + Math.Min(maxBoxes, boxes.Count);
            if (pc < 1) pc = 1;
            byte[] pr = new byte[pc], pg = new byte[pc], pb = new byte[pc];
            for (int k = 0; k < fixedN; k++) {
                pr[k] = fixedColors[k][0]; pg[k] = fixedColors[k][1]; pb[k] = fixedColors[k][2];
            }
            for (int k = 0; k < boxes.Count && fixedN + k < pc; k++) {
                SixelBin[] bx = boxes[k]; double sr = 0, sg = 0, sbv = 0; long sw = 0;
                for (int j = 0; j < bx.Length; j++) {
                    SixelBin b = bx[j]; long w = b.W;
                    sr += (b.R * 8 + 4) * w; sg += (b.G * 8 + 4) * w; sbv += (b.B * 8 + 4) * w; sw += w;
                }
                pr[fixedN + k] = ToByte(sr / sw); pg[fixedN + k] = ToByte(sg / sw); pb[fixedN + k] = ToByte(sbv / sw);
            }
            int[] p32r = new int[pc], p32g = new int[pc], p32b = new int[pc];
            for (int k = 0; k < pc; k++) { p32r[k] = (pr[k] + 4) >> 3; p32g[k] = (pg[k] + 4) >> 3; p32b[k] = (pb[k] + 4) >> 3; }
            ushort[] lut = new ushort[32768];
            for (int bi = 0; bi < 32768; bi++) {
                int br = (bi >> 10) & 31, bg = (bi >> 5) & 31, bb = bi & 31;
                int bk = 0, bd = int.MaxValue;
                for (int k = 0; k < pc; k++) {
                    int dr = br - p32r[k], dg = bg - p32g[k], db = bb - p32b[k];
                    int d = dr * dr * 30 + dg * dg * 59 + db * db * 11;
                    if (d < bd) { bd = d; bk = k; }
                }
                lut[bi] = (ushort)bk;
            }
            SixelPalette p = new SixelPalette();
            p.Count = pc; p.R = pr; p.G = pg; p.B = pb; p.Lut = lut;
            return p;
        }

        public static SixelPalette BuildSixelPalette(PixelArt art) {
            // До 255 цветов: 256-й индекс (255) резервируется под цвет фона терминала в Sixel-кадре.
            int n = art.R.Length;
            int[] hist = new int[32768];
            for (int i = 0; i < n; i++) {
                int bi = ((art.R[i] >> 3) << 10) | ((art.G[i] >> 3) << 5) | (art.B[i] >> 3);
                hist[bi]++;
            }
            return BuildSixelPaletteFromHist(hist, 255, null);
        }

        // Акцентный цвет обложки (самый насыщенный яркий оттенок) - для деталей кассеты.
        private static void ComputeAccent(PixelArt art, out double ar, out double ag, out double ab) {
            int n = art.R.Length;
            double best = -1;
            double sumR = 0, sumG = 0, sumB = 0, sumW = 0;
            for (int i = 0; i < n; i += 67) {
                int r = art.R[i], g = art.G[i], b = art.B[i];
                int mx = Math.Max(r, Math.Max(g, b)), mn = Math.Min(r, Math.Min(g, b));
                int sat = mx - mn;
                double score = sat * (0.30 + mx / 255.0) * (mx >= 60 ? 1.0 : mx / 60.0);
                if (score > best) {
                    best = score;
                    sumR = r; sumG = g; sumB = b; sumW = 1;
                } else if (score > best * 0.88 && score > 8) {
                    sumR += r; sumG += g; sumB += b; sumW++;
                }
            }
            if (best <= 8) { ar = 236; ag = 174; ab = 86; return; }
            ar = sumR / sumW; ag = sumG / sumW; ab = sumB / sumW;
            double avg = (ar + ag + ab) / 3.0;
            ar = Math.Max(0, Math.Min(255, avg + (ar - avg) * 1.30));
            ag = Math.Max(0, Math.Min(255, avg + (ag - avg) * 1.30));
            ab = Math.Max(0, Math.Min(255, avg + (ab - avg) * 1.30));
        }

        // Палитра для стиля "кассета": фиксированные цвета корпуса/этикетки/ленты + адаптивные цвета обложки.
        public static SixelPalette BuildSixelCassettePalette(PixelArt art) {
            int n = art.R.Length;
            int[] hist = new int[32768];
            for (int i = 0; i < n; i += 2) {
                int bi = ((art.R[i] >> 3) << 10) | ((art.G[i] >> 3) << 5) | (art.B[i] >> 3);
                hist[bi] += 2;
            }
            double accR, accG, accB;
            ComputeAccent(art, out accR, out accG, out accB);
            List<byte[]> fixedColors = new List<byte[]>();
            int[,] ui = new int[,] {
                {26,29,36}, {38,43,54}, {52,58,72}, {72,80,98}, {104,114,134}, {158,168,188}, {16,18,24},
                {246,241,229}, {230,223,207}, {172,164,146}, {120,112,98},
                {9,11,16}, {20,23,30}, {46,52,66}, {112,122,142},
                {40,29,20}, {64,46,31}, {96,71,49},
                {240,237,230}, {206,202,192}, {158,154,145}, {18,20,26}, {48,52,64},
                {186,194,210}, {86,92,106}, {14,16,22}
            };
            for (int i = 0; i < ui.GetLength(0); i++) {
                fixedColors.Add(new byte[] { (byte)ui[i, 0], (byte)ui[i, 1], (byte)ui[i, 2] });
            }
            fixedColors.Add(new byte[] { ToByte(accR), ToByte(accG), ToByte(accB) });
            fixedColors.Add(new byte[] { ToByte(accR * 0.55), ToByte(accG * 0.55), ToByte(accB * 0.55) });
            return BuildSixelPaletteFromHist(hist, 255 - fixedColors.Count, fixedColors);
        }

        private static int SixelMap(SixelPalette pal, double r, double g, double b) {
            int ir = (int)Math.Round(r), ig = (int)Math.Round(g), ib = (int)Math.Round(b);
            if (ir < 0) ir = 0; if (ir > 255) ir = 255;
            if (ig < 0) ig = 0; if (ig > 255) ig = 255;
            if (ib < 0) ib = 0; if (ib > 255) ib = 255;
            return pal.Lut[((ir >> 3) << 10) | ((ig >> 3) << 5) | (ib >> 3)];
        }

        private static void SixelEmitRun(StringBuilder sb, int run, char ch) {
            if (run <= 0) return;
            if (run > 3) { sb.Append('!'); sb.Append(run); sb.Append(ch); }
            else { for (int i = 0; i < run; i++) sb.Append(ch); }
        }

        private static string EncodeSixel(SixelPalette pal, int IW, int IH, double[] cr, double[] cg, double[] cb, bool[] op, int bgR, int bgG, int bgB) {
            // Кадр непрозрачный на весь прямоугольник: прозрачные пиксели заливаются цветом фона терминала (регистр pc).
            // Так новый Sixel-кадр полностью заменяет старый в тех же знакоместах - без очистки и мерцания.
            int pc = pal.Count;
            if (pc > 255) pc = 255;
            short[] idx = new short[IW * IH];
            for (int i = 0; i < idx.Length; i++) idx[i] = op[i] ? (short)SixelMap(pal, cr[i], cg[i], cb[i]) : (short)pc;
            StringBuilder sb = new StringBuilder(IW * IH / 3 + 4096);
            sb.Append(ESC).Append("P0;1;0q\"1;1;").Append(IW).Append(';').Append(IH);
            for (int k = 0; k < pc; k++) {
                sb.Append('#').Append(k).Append(";2;");
                sb.Append((int)Math.Round(pal.R[k] * 100.0 / 255.0)).Append(';');
                sb.Append((int)Math.Round(pal.G[k] * 100.0 / 255.0)).Append(';');
                sb.Append((int)Math.Round(pal.B[k] * 100.0 / 255.0));
            }
            bgR = clampInt(bgR, 0, 255); bgG = clampInt(bgG, 0, 255); bgB = clampInt(bgB, 0, 255);
            sb.Append('#').Append(pc).Append(";2;");
            sb.Append((int)Math.Round(bgR * 100.0 / 255.0)).Append(';');
            sb.Append((int)Math.Round(bgG * 100.0 / 255.0)).Append(';');
            sb.Append((int)Math.Round(bgB * 100.0 / 255.0));
            byte[][] masks = new byte[pc + 1][];
            for (int k = 0; k <= pc; k++) masks[k] = new byte[IW];
            int[] present = new int[pc + 1];
            int[] stamp = new int[pc + 1];
            int bandNo = 0;
            for (int y0 = 0; y0 < IH; y0 += 6) {
                bandNo++;
                int rows = Math.Min(6, IH - y0);
                int np = 0;
                for (int y = 0; y < rows; y++) {
                    int ro = (y0 + y) * IW;
                    for (int x = 0; x < IW; x++) {
                        short k = idx[ro + x];
                        if (stamp[k] != bandNo) { stamp[k] = bandNo; present[np++] = k; Array.Clear(masks[k], 0, IW); }
                        masks[k][x] |= (byte)(1 << y);
                    }
                }
                bool first = true;
                for (int pi = 0; pi < np; pi++) {
                    int k = present[pi];
                    if (!first) sb.Append('$');
                    first = false;
                    sb.Append('#').Append(k);
                    byte[] mk = masks[k];
                    char prev = '\0'; int run = 0;
                    for (int x = 0; x < IW; x++) {
                        char ch = (char)(63 + mk[x]);
                        if (ch == prev) run++;
                        else { SixelEmitRun(sb, run, prev); prev = ch; run = 1; }
                    }
                    SixelEmitRun(sb, run, prev);
                }
                if (y0 + 6 < IH) sb.Append('-');
            }
            sb.Append(ESC).Append('\\');
            return sb.ToString();
        }

        // Стиль "арт": квадратная HD-обложка (полноцветная текстура 1024x1024), вписанная в область.
        public static string RenderArtSixel(SixelPalette pal, PixelArt art, int IW, int IH, int bgR, int bgG, int bgB) {
            if (IW < 8 || IH < 8) return null;
            int n = IW * IH;
            double[] cr = new double[n], cg = new double[n], cb = new double[n];
            bool[] op = new bool[n];
            int side = Math.Min(IW, IH);
            int xo = (IW - side) / 2, yo = (IH - side) / 2;
            int aw = art.Width, ah = art.Height;
            for (int y = 0; y < side; y++) {
                int sy0 = clampInt((int)Math.Floor(y * (double)ah / side), 0, ah - 1);
                int sy1 = clampInt((int)Math.Ceiling((y + 1) * (double)ah / side), sy0 + 1, ah);
                int ro = (yo + y) * IW + xo;
                for (int x = 0; x < side; x++) {
                    int sx0 = clampInt((int)Math.Floor(x * (double)aw / side), 0, aw - 1);
                    int sx1 = clampInt((int)Math.Ceiling((x + 1) * (double)aw / side), sx0 + 1, aw);
                    int sr = 0, sg = 0, sb = 0, cnt = 0;
                    for (int yy = sy0; yy < sy1; yy++) {
                        int rr = yy * aw;
                        for (int xx = sx0; xx < sx1; xx++) { int ai = rr + xx; sr += art.R[ai]; sg += art.G[ai]; sb += art.B[ai]; cnt++; }
                    }
                    int o = ro + x;
                    cr[o] = (double)sr / cnt; cg[o] = (double)sg / cnt; cb[o] = (double)sb / cnt; op[o] = true;
                }
            }
            UnsharpOutputDouble(cr, cg, cb, op, IW, IH, 0.35);
            return EncodeSixel(pal, IW, IH, cr, cg, cb, op, bgR, bgG, bgB);
        }

        // 3D-обложка в HD-арте: вращающаяся карточка с настоящей текстурой (без символьной сетки), фон - цвет терминала.
        public static string RenderSlabSixel(SixelPalette pal, PixelArt art, int angleStep, int steps, int IW, int IH, int bgR, int bgG, int bgB) {
            if (IW < 8 || IH < 8) return null;
            if (steps < 4) steps = 48;
            int n = IW * IH;
            double[] cr = new double[n], cg = new double[n], cb = new double[n];
            bool[] op = new bool[n];
            double cx = IW / 2.0, cy = IH / 2.0;
            double S = Math.Min(IW, IH);
            int st = ((angleStep % steps) + steps) % steps;
            double theta = st * (2.0 * Math.PI / steps);
            double c = Math.Cos(theta), s = Math.Sin(theta);
            double ac = Math.Abs(c), asn = Math.Abs(s);
            double Hf = S * 0.94;
            // 3D-обложка чуть уже квадрата: портретная карточка (0.88 ширины от высоты), обложка вписывается
            // по высоте с небольшим центральным кадрированием по бокам (без искажения пропорций).
            double texAspect = art.Width / (double)art.Height;
            double Wf = Hf * 0.88;
            double slabSrcX0 = 0.5 * (1.0 - Wf / (Hf * texAspect));
            double slabSrcXW = Wf / (Hf * texAspect);
            double D = Math.Max(S * 0.09, 2.0);
            double fw = Wf * ac, strip = D * asn;
            double tw = fw + strip;
            double xL = cx - tw / 2.0;
            double yT = cy - Hf / 2.0, yB = cy + Hf / 2.0;
            int aw = art.Width, ah = art.Height;
            int py0 = Math.Max(0, (int)Math.Floor(yT)), py1 = Math.Min(IH - 1, (int)Math.Ceiling(yB) - 1);
            int ix0 = Math.Max(0, (int)Math.Floor(xL)), ix1 = Math.Min(IW - 1, (int)Math.Ceiling(xL + tw) - 1);
            bool stripLeft = (s >= 0);
            for (int y = py0; y <= py1; y++) {
                double yc = y + 0.5;
                if (yc < yT || yc >= yB) continue;
                double v0 = (y - yT) / Hf, v1 = (y + 1.0 - yT) / Hf;
                if (v0 < 0) v0 = 0; if (v1 > 1) v1 = 1;
                int sy0 = clampInt((int)Math.Floor(v0 * ah), 0, ah - 1);
                int sy1 = clampInt((int)Math.Ceiling(v1 * ah), sy0 + 1, ah);
                for (int x = ix0; x <= ix1; x++) {
                    double rel = (x + 0.5) - xL;
                    if (rel < 0 || rel >= tw) continue;
                    int o = y * IW + x;
                    double face0 = stripLeft ? strip : 0.0;
                    double face1 = face0 + fw;
                    if (fw > 0.35 && rel >= face0 && rel < face1) {
                        double u0 = (rel - 0.5 - face0) / fw, u1 = (rel + 0.5 - face0) / fw;
                        if (u0 < 0) u0 = 0; if (u1 > 1) u1 = 1;
                        int sx0 = clampInt((int)Math.Floor((slabSrcX0 + u0 * slabSrcXW) * aw), 0, aw - 1);
                        int sx1 = clampInt((int)Math.Ceiling((slabSrcX0 + u1 * slabSrcXW) * aw), sx0 + 1, aw);
                        int sr = 0, sg = 0, sb = 0, cnt = 0;
                        for (int yy = sy0; yy < sy1; yy++) {
                            int rr = yy * aw;
                            for (int xx = sx0; xx < sx1; xx++) { int ai = rr + xx; sr += art.R[ai]; sg += art.G[ai]; sb += art.B[ai]; cnt++; }
                        }
                        double vv = (yc - yT) / Hf; if (vv < 0) vv = 0; if (vv > 1) vv = 1;
                        double br0 = (double)sr / cnt, bg0 = (double)sg / cnt, bb0 = (double)sb / cnt;
                        double shade = 0.72 + 0.28 * ac;
                        double r0, g0, b0;
                        if (c >= 0) {
                            r0 = br0 * shade; g0 = bg0 * shade; b0 = bb0 * shade;
                        } else {
                            double sh2 = shade * 0.90;
                            r0 = br0 * sh2 * 0.58; g0 = bg0 * sh2 * 0.62; b0 = bb0 * sh2 * 0.78;
                            double ux = ((rel - face0) / fw) * Wf, uy = vv * Hf;
                            double ed = Math.Min(Math.Min(ux, Wf - ux), Math.Min(uy, Hf - uy));
                            if (ed < 1.4) {
                                r0 = 124 * shade; g0 = 120 * shade; b0 = 186 * shade;
                            }
                        }
                        if (strip > 0.35) {
                            double edgeDist = stripLeft ? (rel - strip) : (fw - rel);
                            if (edgeDist >= 0 && edgeDist < 1.0) { r0 += 24; g0 += 24; b0 += 32; }
                        }
                        cr[o] = r0; cg[o] = g0; cb[o] = b0; op[o] = true;
                    } else if (strip > 0.05 && rel >= (stripLeft ? 0.0 : fw) && rel < (stripLeft ? strip : tw)) {
                        double kk = (rel - (stripLeft ? 0.0 : fw)) / strip;
                        double toward = stripLeft ? kk : (1.0 - kk);
                        double lum = 0.72 + 0.28 * toward;
                        if (kk < 0.34) lum *= 0.86;
                        double vv = 0.94 + 0.08 * (1.0 - (yc - yT) / Hf);
                        cr[o] = 196 * lum * vv; cg[o] = 192 * lum * vv; cb[o] = 240 * lum * vv; op[o] = true;
                    }
                }
            }
            UnsharpOutputDouble(cr, cg, cb, op, IW, IH, 0.45);
            return EncodeSixel(pal, IW, IH, cr, cg, cb, op, bgR, bgG, bgB);
        }

        private static double Clamp01(double v) { if (v < 0) return 0; if (v > 1) return 1; return v; }
        private static double RoundRectSdf(double px, double py, double cx, double cy, double hw, double hh, double r) {
            double dx = Math.Abs(px - cx) - (hw - r);
            double dy = Math.Abs(py - cy) - (hh - r);
            double ax = Math.Max(dx, 0.0), ay = Math.Max(dy, 0.0);
            return Math.Sqrt(ax * ax + ay * ay) + Math.Min(Math.Max(dx, dy), 0.0) - r;
        }
        private static void OverPixel(ref double r, ref double g, ref double b, ref double a, double sr, double sg, double sb, double sa) {
            if (sa <= 0.0001) return;
            if (sa > 1.0) sa = 1.0;
            if (a <= 0.0001) { r = sr; g = sg; b = sb; a = sa; return; }
            double na = sa + a * (1.0 - sa);
            r = (sr * sa + r * a * (1.0 - sa)) / na;
            g = (sg * sa + g * a * (1.0 - sa)) / na;
            b = (sb * sa + b * a * (1.0 - sa)) / na;
            a = na;
        }

        // Рисование ретро-кассеты: корпус с фаской и винтами, бумажная этикетка с квадратной обложкой,
        // окно с двумя вращающимися бобинами и лентой. Используется и для Sixel (HD), и для запасных символьных режимов.
        private static void RenderCassetteToBuffer(PixelArt art, int IW, int IH, int tick, int steps, double[] cr, double[] cg, double[] cb, bool[] op) {
            double pad = 0.035;
            double sw = Math.Min(IW * (1.0 - 2.0 * pad), IH * (1.0 - 2.0 * pad) * 1.60);
            double sh = sw / 1.60;
            if (sh > IH * (1.0 - 2.0 * pad)) { sh = IH * (1.0 - 2.0 * pad); sw = sh * 1.60; }
            double cx = IW / 2.0, cy = IH / 2.0;
            double x0 = cx - sw / 2.0, y0 = cy - sh / 2.0;
            double shellR = sh * 0.055;
            double labW = sw * 0.86, labH = sh * 0.56, labCy = y0 + sh * 0.365, labR = sh * 0.045;
            double artSide = labH - sh * 0.06;
            double winHw = sw * 0.335, winHh = sh * 0.115, winCy = y0 + sh * 0.80, winR = sh * 0.065;
            double reelR = winHh * 0.80;
            double reelDx = sw * 0.165;
            double accR, accG, accB;
            ComputeAccent(art, out accR, out accG, out accB);
            int stp = Math.Max(1, steps);
            int tk = ((tick % stp) + stp) % stp;
            double theta = tk * (2.0 * Math.PI / stp);
            int aw = art.Width, ah = art.Height;
            int ix0 = Math.Max(0, (int)Math.Floor(x0) - 1), ix1 = Math.Min(IW - 1, (int)Math.Ceiling(x0 + sw) + 1);
            int iy0 = Math.Max(0, (int)Math.Floor(y0) - 1), iy1 = Math.Min(IH - 1, (int)Math.Ceiling(y0 + sh) + 1);
            double invSh = 1.0 / sh;
            for (int y = iy0; y <= iy1; y++) {
                double py = y + 0.5;
                for (int x = ix0; x <= ix1; x++) {
                    double px = x + 0.5;
                    double sdf = RoundRectSdf(px, py, cx, cy, sw / 2.0, sh / 2.0, shellR);
                    double cov = Clamp01(0.5 - sdf);
                    if (cov <= 0.0) continue;
                    double ar = 0, ag = 0, ab = 0, aa = 0;
                    double v = (py - y0) * invSh;
                    // 1. Корпус: тёмный графит с вертикальным градиентом, фаска и блик по краю
                    double tv = Clamp01(v);
                    double sr = 58 - 26 * tv, sg = 64 - 28 * tv, sb = 80 - 34 * tv;
                    double e = -sdf;
                    if (e < 1.6) {
                        double k = (1.0 - e / 1.6) * 0.78;
                        sr += (170 - sr) * k; sg += (180 - sg) * k; sb += (200 - sb) * k;
                    } else if (e < 4.2) {
                        double k = (1.0 - (e - 1.6) / 2.6) * 0.40;
                        sr *= 1.0 - k; sg *= 1.0 - k; sb *= 1.0 - k;
                    }
                    OverPixel(ref ar, ref ag, ref ab, ref aa, sr, sg, sb, cov);
                    // 2. Винты в углах
                    for (int si = 0; si < 4; si++) {
                        double scx = x0 + sw * ((si % 2 == 0) ? 0.042 : 0.958);
                        double scy = y0 + sh * ((si < 2) ? 0.062 : 0.938);
                        double srad = sh * 0.023;
                        double dx = px - scx, dy = py - scy;
                        double ds = Math.Sqrt(dx * dx + dy * dy);
                        if (ds < srad + 0.5) {
                            double scov = Clamp01(srad + 0.5 - ds) * cov;
                            double cr2 = 168, cg2 = 176, cb2 = 192;
                            if (ds > srad * 0.70) { cr2 = 92; cg2 = 98; cb2 = 114; }
                            if (Math.Abs(dx) < srad * 0.17 || Math.Abs(dy) < srad * 0.17) { cr2 = 44; cg2 = 48; cb2 = 60; }
                            OverPixel(ref ar, ref ag, ref ab, ref aa, cr2, cg2, cb2, scov);
                        }
                    }
                    // 3. Бумажная этикетка
                    double lsdf = RoundRectSdf(px, py, cx, labCy, labW / 2.0, labH / 2.0, labR);
                    if (lsdf < 1.0) {
                        double lcov = Clamp01(0.5 - lsdf) * cov;
                        if (lcov > 0) {
                            double lv = (py - (labCy - labH / 2.0)) / labH;
                            double lu = (px - (cx - labW / 2.0)) / labW;
                            double pt = Clamp01(lv);
                            double lr = 246 - 16 * pt, lg = 241 - 18 * pt, lb = 229 - 22 * pt;
                            double le = -lsdf;
                            if (le < 2.0) {
                                double k = (1.0 - le / 2.0) * 0.42;
                                lr += (160 - lr) * k; lg += (150 - lg) * k; lb += (130 - lb) * k;
                            }
                            bool isAccent = false;
                            if (lu > 0.045 && lu < 0.075 && lv > 0.16 && lv < 0.84) isAccent = true;
                            if (lu > 0.925 && lu < 0.955 && lv > 0.16 && lv < 0.84) isAccent = true;
                            if (isAccent) { lr = accR; lg = accG; lb = accB; }
                            if (!isAccent && lu > 0.315 && lu < 0.685) {
                                // место под обложку - без линий
                            } else {
                                for (int li = 0; li < 4; li++) {
                                    double lineV = 0.22 + li * 0.16;
                                    double lineEnd = (li % 2 == 0) ? 0.285 : 0.255;
                                    if (Math.Abs(lv - lineV) < 0.022) {
                                        if ((lu > 0.105 && lu < lineEnd) || (lu > 1.0 - lineEnd && lu < 0.895)) { lr = 126; lg = 118; lb = 103; break; }
                                    }
                                }
                            }
                            OverPixel(ref ar, ref ag, ref ab, ref aa, lr, lg, lb, lcov);
                        }
                    }
                    // 4. Квадратная обложка на этикетке (полная, без обрезки, с лёгкой рамкой)
                    double ax0 = cx - artSide / 2.0, ay0 = labCy - artSide / 2.0;
                    double asdf = RoundRectSdf(px, py, cx, labCy, artSide / 2.0, artSide / 2.0, sh * 0.024);
                    if (asdf < 1.5) {
                        double acov = Clamp01(0.5 - asdf) * cov;
                        if (acov > 0) {
                            double au = (px - ax0) / artSide, av = (py - ay0) / artSide;
                            if (au < 0) au = 0; if (au > 1) au = 1;
                            if (av < 0) av = 0; if (av > 1) av = 1;
                            double scale = aw / artSide;
                            double sxf = au * aw, syf = av * ah;
                            double half = Math.Max(0.5, scale * 0.5);
                            int sx0 = clampInt((int)Math.Floor(sxf - half), 0, aw - 1);
                            int sx1 = clampInt((int)Math.Ceiling(sxf + half), sx0 + 1, aw);
                            int sy0 = clampInt((int)Math.Floor(syf - half), 0, ah - 1);
                            int sy1 = clampInt((int)Math.Ceiling(syf + half), sy0 + 1, ah);
                            int srS = 0, sgS = 0, sbS = 0, cntS = 0;
                            for (int yy = sy0; yy < sy1; yy++) {
                                int rr = yy * aw;
                                for (int xx = sx0; xx < sx1; xx++) { int ai = rr + xx; srS += art.R[ai]; sgS += art.G[ai]; sbS += art.B[ai]; cntS++; }
                            }
                            double artR = (double)srS / cntS, artG = (double)sgS / cntS, artB = (double)sbS / cntS;
                            if (-asdf < 1.2) { artR *= 0.86; artG *= 0.86; artB *= 0.86; }
                            OverPixel(ref ar, ref ag, ref ab, ref aa, artR, artG, artB, acov);
                        }
                    }
                    // 5. Окно с лентой и вращающимися бобинами
                    double wsdf = RoundRectSdf(px, py, cx, winCy, winHw, winHh, winR);
                    if (wsdf < 1.0) {
                        double wcov = Clamp01(0.5 - wsdf) * cov;
                        if (wcov > 0) {
                            double wt = Clamp01((py - (winCy - winHh)) / (2.0 * winHh));
                            double wr = 18 - 6 * wt, wg = 21 - 7 * wt, wb = 28 - 8 * wt;
                            double lx = cx - reelDx, rx = cx + reelDx, ry = winCy;
                            // лента между бобинами (нижняя ветвь)
                            double bandY = ry + reelR * 0.58;
                            if (Math.Abs(py - bandY) < reelR * 0.13 && px > lx && px < rx) { wr = 74; wg = 53; wb = 35; }
                            for (int side = -1; side <= 1; side += 2) {
                                double rcx = cx + side * reelDx;
                                double dx = px - rcx, dy = py - ry;
                                double d = Math.Sqrt(dx * dx + dy * dy);
                                if (d < reelR) {
                                    double tr = 72, tg = 52, tb = 34;
                                    double ring = 0.5 + 0.5 * Math.Sin(d / Math.Max(0.5, reelR) * 34.0);
                                    tr += ring * 16 - 5; tg += ring * 12 - 4; tb += ring * 8 - 2;
                                    if (d > reelR * 0.92) { tr = 46; tg = 33; tb = 22; }
                                    wr = tr; wg = tg; wb = tb;
                                    double rh = reelR * 0.50;
                                    if (d < rh) {
                                        double hr = 240, hg = 237, hb = 230;
                                        if (d > rh * 0.85) { hr = 176; hg = 172; hb = 163; }
                                        if (d < rh * 0.29) { hr = 16; hg = 18; hb = 24; }
                                        else {
                                            double ang = Math.Atan2(dy, dx) - theta;
                                            double sector = Math.Sin(ang * 6.0);
                                            if (d > rh * 0.44 && d < rh * 0.78 && sector > 0.30) { hr = 48; hg = 52; hb = 64; }
                                        }
                                        wr = hr; wg = hg; wb = hb;
                                    }
                                }
                            }
                            // блик стекла
                            double diag = (px - cx) * 0.45 + (py - winCy) + sw * 0.03;
                            if (diag > -winHh * 0.62 && diag < -winHh * 0.28) {
                                double k = 0.12;
                                wr += (255 - wr) * k; wg += (255 - wg) * k; wb += (255 - wb) * k;
                            }
                            double we = -wsdf;
                            if (we < 1.8) {
                                double k = (1.0 - we / 1.8) * 0.78;
                                wr += (118 - wr) * k; wg += (128 - wg) * k; wb += (148 - wb) * k;
                            }
                            OverPixel(ref ar, ref ag, ref ab, ref aa, wr, wg, wb, wcov);
                        }
                    }
                    // 6. Нижний паз корпуса
                    double bsdf = RoundRectSdf(px, py, cx, y0 + sh * 0.958, sw * 0.11, sh * 0.020, sh * 0.018);
                    if (bsdf < 1.0) {
                        double bcov = Clamp01(0.5 - bsdf) * cov;
                        if (bcov > 0) OverPixel(ref ar, ref ag, ref ab, ref aa, 18, 20, 27, bcov);
                    }
                    if (aa > 0.25) {
                        int o = y * IW + x;
                        cr[o] = ar; cg[o] = ag; cb[o] = ab; op[o] = true;
                    }
                }
            }
        }

        public static string RenderCassetteSixel(SixelPalette pal, PixelArt art, int tick, int steps, int IW, int IH, int bgR, int bgG, int bgB) {
            if (IW < 8 || IH < 8) return null;
            int n = IW * IH;
            double[] cr = new double[n], cg = new double[n], cb = new double[n];
            bool[] op = new bool[n];
            RenderCassetteToBuffer(art, IW, IH, tick, steps, cr, cg, cb, op);
            return EncodeSixel(pal, IW, IH, cr, cg, cb, op, bgR, bgG, bgB);
        }

        public static string[] RenderCassetteRows(PixelArt art, int W, int H, int tick, int steps, int mode) {
            if (steps < 4) steps = 24;
            if (mode == 3) {
                int IW = W * 2, IH = H * 4;
                double[] cr = new double[IW * IH], cg = new double[IW * IH], cb = new double[IW * IH];
                bool[] op = new bool[IW * IH];
                RenderCassetteToBuffer(art, IW, IH, tick, steps, cr, cg, cb, op);
                return RowsFromBraille(cr, cg, cb, op, W, H);
            } else if (mode == 2) {
                int IW = W * 2, IH = H * 2;
                double[] cr = new double[IW * IH], cg = new double[IW * IH], cb = new double[IW * IH];
                bool[] op = new bool[IW * IH];
                RenderCassetteToBuffer(art, IW, IH, tick, steps, cr, cg, cb, op);
                return RowsFromQuadrants(cr, cg, cb, op, W, H);
            } else {
                int IW = W, IH = H * 2;
                double[] cr = new double[IW * IH], cg = new double[IW * IH], cb = new double[IW * IH];
                bool[] op = new bool[IW * IH];
                RenderCassetteToBuffer(art, IW, IH, tick, steps, cr, cg, cb, op);
                return RowsFromSlab(cr, cg, cb, op, W, H);
            }
        }
    }
}
'@
        }
    } catch { }
}

function Get-CoverTags {
    # Читает теги исполнитель/название/альбом из файла (ID3v2 / FLAC Vorbis comment), кэширует.
    param([string]$Path)
    if (-not $script:CoverTagCache) { $script:CoverTagCache = @{} }
    $key = $Path
    try {
        $fi = Get-Item -LiteralPath $Path -ErrorAction Stop
        $key = $Path + '|' + $fi.Length + '|' + $fi.LastWriteTimeUtc.Ticks
    } catch { }
    if ($script:CoverTagCache.ContainsKey($key)) { return $script:CoverTagCache[$key] }
    $res = @{ Artist = ''; Title = ''; Album = '' }
    try {
        if ($script:CoverArtReady) {
            $t = [PsRadio.CoverReader]::ReadTags($Path)
            if ($null -ne $t -and $t.Length -ge 3) {
                $res.Artist = [string]$t[0]
                $res.Title = [string]$t[1]
                $res.Album = [string]$t[2]
            }
        }
    } catch { }
    if ($script:CoverTagCache.Count -gt 300) { $script:CoverTagCache = @{} }
    $script:CoverTagCache[$key] = $res
    return $res
}

function Get-CoverInfo {
    $empty = @{ Kind = 'none'; Key = ''; Url = ''; Path = ''; Seed = 7; AllowOnline = $false; Artist = ''; Title = ''; Album = ''; Fallback = '' }
    $src = $script:CurrentSource
    if ($src -eq 'vk') {
        $t = Get-VkActiveTrack
        if ($t) {
            $u = ''
            if ($null -ne $t.PSObject.Properties['CoverUrl']) { $u = [string]$t.CoverUrl }
            if ($u) { return @{ Kind = 'url'; Key = ('u:' + $u); Url = $u; Path = ''; Seed = 7; AllowOnline = $false; Artist = ''; Title = ''; Album = ''; Fallback = '' } }
            # обложки нет - попробуем найти в интернете по исполнителю и названию
            $ar = ''; $ti = ''
            if ($null -ne $t.PSObject.Properties['Artist']) { $ar = [string]$t.Artist }
            if ($null -ne $t.PSObject.Properties['Title']) { $ti = [string]$t.Title }
            $allow = ($ar -and $ti)
            return @{ Kind = 'none'; Key = ''; Url = ''; Path = ''; Seed = 7; AllowOnline = [bool]$allow; Artist = $ar; Title = $ti; Album = ''; Fallback = [string]$t.Name }
        }
        return $empty
    }
    if ($src -eq 'yandex') {
        $t = Get-YandexActiveTrack
        if ($t) {
            $u = ''
            if ($null -ne $t.PSObject.Properties['ThumbUrl']) { $u = [string]$t.ThumbUrl }
            $ar = ''; $ti = ''
            if ($null -ne $t.PSObject.Properties['Artist']) { $ar = [string]$t.Artist }
            if ($null -ne $t.PSObject.Properties['Title']) { $ti = [string]$t.Title }
            $allow = [bool]($ar -and $ti)
            if ($u) { return @{ Kind = 'url'; Key = ('ya:' + $u); Url = $u; Path = ''; Seed = 7; AllowOnline = $allow; Artist = $ar; Title = $ti; Album = ''; Fallback = [string]$t.Name } }
            return @{ Kind = 'none'; Key = ''; Url = ''; Path = ''; Seed = 7; AllowOnline = $allow; Artist = $ar; Title = $ti; Album = ''; Fallback = [string]$t.Name }
        }
        return $empty
    }
    if ($src -eq 'music') {
        if ($script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Music.Count) {
            $t = $script:Music[$script:CurrentIndex]
            $key = 'f:' + $t.Path
            try {
                $fi = Get-Item -LiteralPath $t.Path -ErrorAction Stop
                $key += '|' + $fi.Length + '|' + $fi.LastWriteTimeUtc.Ticks
            } catch { }
            $ar = ''; $ti = ''; $al = ''
            $tags = Get-CoverTags -Path $t.Path
            if ($tags) {
                $ar = [string]$tags.Artist
                $ti = [string]$tags.Title
                $al = [string]$tags.Album
            }
            $base = [string]$t.Name
            $slash = $base.LastIndexOf('\')
            if ($slash -ge 0) { $base = $base.Substring($slash + 1) }
            $fbArtist = ''; $fbTitle = ''
            $dash = $base.IndexOf(' - ')
            if ($dash -gt 0) {
                $fbArtist = $base.Substring(0, $dash).Trim()
                $fbTitle = $base.Substring($dash + 3).Trim()
            }
            $tagTitle = $ti
            if (-not $ar -and $fbArtist) { $ar = $fbArtist }
            if (-not $ti -and $fbTitle) { $ti = $fbTitle }
            # онлайн-поиск: если есть исполнитель и название (из тегов или из имени файла "Исполнитель - Название"),
            # либо есть тег названия
            $allow = $false
            if ($ar -and $ti) { $allow = $true }
            elseif ($tagTitle) { $allow = $true }
            return @{ Kind = 'file'; Key = $key; Url = ''; Path = $t.Path; Seed = 3; AllowOnline = $allow; Artist = $ar; Title = $ti; Album = $al; Fallback = $base }
        }
        return $empty
    }
    if ($src -eq 'radio') { return @{ Kind = 'none'; Key = ''; Url = ''; Path = ''; Seed = 5; AllowOnline = $false; Artist = ''; Title = ''; Album = ''; Fallback = '' } }
    if ($script:Tab -eq 'vk') { return @{ Kind = 'none'; Key = ''; Url = ''; Path = ''; Seed = 7; AllowOnline = $false; Artist = ''; Title = ''; Album = ''; Fallback = '' } }
    if ($script:Tab -eq 'yandex') { return @{ Kind = 'none'; Key = ''; Url = ''; Path = ''; Seed = 7; AllowOnline = $false; Artist = ''; Title = ''; Album = ''; Fallback = '' } }
    if ($script:Tab -eq 'music') { return @{ Kind = 'none'; Key = ''; Url = ''; Path = ''; Seed = 3; AllowOnline = $false; Artist = ''; Title = ''; Album = ''; Fallback = '' } }
    return @{ Kind = 'none'; Key = ''; Url = ''; Path = ''; Seed = 5; AllowOnline = $false; Artist = ''; Title = ''; Album = ''; Fallback = '' }
}

function Get-CoverHttpBytes {
    param([string]$Url, [int]$TimeoutMs = 5000)
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    $req = [System.Net.HttpWebRequest]::Create($Url)
    $req.Method = 'GET'
    $req.Timeout = $TimeoutMs
    $req.ReadWriteTimeout = $TimeoutMs
    $req.UserAgent = 'PsRadio/1.0'
    $req.Accept = '*/*'
    $resp = $req.GetResponse()
    try {
        $ms = New-Object System.IO.MemoryStream
        $stream = $resp.GetResponseStream()
        try { $stream.CopyTo($ms) } finally { $stream.Close() }
        return ,$ms.ToArray()
    } finally { $resp.Close() }
}

function Get-CoverHttpText {
    param([string]$Url, [int]$TimeoutMs = 4000)
    $b = Get-CoverHttpBytes -Url $Url -TimeoutMs $TimeoutMs
    return [System.Text.Encoding]::UTF8.GetString($b)
}

function Clean-CoverQueryText {
    param([string]$Text)
    if (-not $Text) { return '' }
    $t = [string]$Text
    $t = $t -replace '\.(mp3|wav|wma|m4a|aac|flac)$', ''
    $t = $t -replace '[\(\[\{][^\)\]\}]*[\)\]\}]', ' '
    $t = $t -replace '\s+', ' '
    return $t.Trim()
}

function Get-ShortHash {
    param([string]$Text)
    $sha = [System.Security.Cryptography.SHA1]::Create()
    try {
        $bytes = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Text))
        return ([BitConverter]::ToString($bytes)).Replace('-', '').ToLowerInvariant().Substring(0, 24)
    } finally { $sha.Dispose() }
}

function Get-OnlineCoverBytes {
    # Поиск обложки в интернете: iTunes Search API, затем Deezer API.
    # Результат кэшируется в памяти и на диске (PsRadioCoverCache), при недоступности сети - пауза 3 минуты.
    param($Info)
    $artist = ''; $title = ''; $album = ''; $fallback = ''
    if ($null -ne $Info.Artist) { $artist = [string]$Info.Artist }
    if ($null -ne $Info.Title) { $title = [string]$Info.Title }
    if ($null -ne $Info.Album) { $album = [string]$Info.Album }
    if ($null -ne $Info.Fallback) { $fallback = [string]$Info.Fallback }
    $cleanArtist = Clean-CoverQueryText $artist
    $cleanTitle = Clean-CoverQueryText $title
    $cleanFallback = Clean-CoverQueryText $fallback
    $term = ''
    if ($cleanArtist -and $cleanTitle) { $term = "$cleanArtist $cleanTitle" }
    elseif ($cleanTitle) { $term = $cleanTitle }
    elseif ($cleanFallback) { $term = $cleanFallback }
    if (-not $term) { return @{ Ok = $false } }
    $key = 'q:' + (Get-ShortHash $term.ToLowerInvariant())
    if (-not $script:CoverOnlineMem) { $script:CoverOnlineMem = @{} }
    if ($script:CoverOnlineMem.ContainsKey($key)) {
        $c = $script:CoverOnlineMem[$key]
        if ($c -is [byte[]]) { return @{ Ok = $true; Data = $c; Key = $key } }
        return @{ Ok = $false }
    }
    $cacheDir = [string]$script:CoverOnlineCacheDir
    if (-not $cacheDir) { $cacheDir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioCoverCache' }
    $diskFile = Join-Path $cacheDir ($key.Substring(2) + '.img')
    try {
        if (Test-Path -LiteralPath $diskFile) {
            $db = [IO.File]::ReadAllBytes($diskFile)
            if ($db.Length -gt 500) {
                $script:CoverOnlineMem[$key] = $db
                return @{ Ok = $true; Data = $db; Key = $key }
            }
        }
    } catch { }
    $cd = $script:CoverOnlineCooldownUntil
    if ($null -ne $cd -and (Get-Date) -lt $cd) { return @{ Ok = $false } }
    $tokens = @()
    foreach ($tk in (($cleanArtist + ' ' + $cleanTitle + ' ' + $cleanFallback) -split '[^\p{L}\p{N}]+')) {
        if ($tk.Length -ge 3) { $tokens += $tk.ToLowerInvariant() }
    }
    $bytes = $null
    $netError = $false
    # --- iTunes Search API ---
    try {
        $itBase = [string]$script:CoverItunesBase
        if (-not $itBase) { $itBase = 'https://itunes.apple.com/search' }
        $url = $itBase + '?term=' + [Uri]::EscapeDataString($term) + '&media=music&entity=song&limit=5'
        $raw = Get-CoverHttpText -Url $url -TimeoutMs 4000
        $data = $raw | ConvertFrom-Json
        $results = @()
        if ($null -ne $data -and $null -ne $data.PSObject.Properties['results'] -and $null -ne $data.results) { $results = @($data.results) }
        foreach ($r in $results) {
            $art = ''
            try { $art = [string]$r.artworkUrl100 } catch { }
            if (-not $art) { continue }
            $candText = (([string]$r.artistName) + ' ' + ([string]$r.trackName) + ' ' + ([string]$r.collectionName)).ToLowerInvariant()
            if ($tokens.Count -gt 0) {
                $hit = $false
                foreach ($tk in $tokens) { if ($candText.Contains($tk)) { $hit = $true; break } }
                if (-not $hit) { continue }
            }
            $imgUrl = $art -replace '100x100bb', '600x600bb'
            $img = Get-CoverHttpBytes -Url $imgUrl -TimeoutMs 5000
            if ($null -ne $img -and $img.Length -gt 500) { $bytes = $img; break }
        }
    } catch { $netError = $true }
    # --- Deezer API ---
    if ($null -eq $bytes) {
        try {
            $dzBase = [string]$script:CoverDeezerBase
            if (-not $dzBase) { $dzBase = 'https://api.deezer.com/search' }
            $url2 = $dzBase + '?q=' + [Uri]::EscapeDataString($term) + '&limit=5'
            $raw2 = Get-CoverHttpText -Url $url2 -TimeoutMs 4000
            $d2 = $raw2 | ConvertFrom-Json
            $items = @()
            if ($null -ne $d2 -and $null -ne $d2.PSObject.Properties['data'] -and $null -ne $d2.data) { $items = @($d2.data) }
            foreach ($r in $items) {
                $cov = ''
                try {
                    $cov = [string]$r.album.cover_xl
                    if (-not $cov) { $cov = [string]$r.album.cover_big }
                } catch { }
                if (-not $cov) { continue }
                $candText = (([string]$r.artist.name) + ' ' + ([string]$r.title) + ' ' + ([string]$r.album.title)).ToLowerInvariant()
                if ($tokens.Count -gt 0) {
                    $hit = $false
                    foreach ($tk in $tokens) { if ($candText.Contains($tk)) { $hit = $true; break } }
                    if (-not $hit) { continue }
                }
                $img = Get-CoverHttpBytes -Url $cov -TimeoutMs 5000
                if ($null -ne $img -and $img.Length -gt 500) { $bytes = $img; break }
            }
        } catch { $netError = $true }
    }
    if ($null -ne $bytes -and $bytes.Length -gt 500) {
        try {
            if (-not (Test-Path -LiteralPath $cacheDir)) { [void](New-Item -ItemType Directory -Path $cacheDir -Force -ErrorAction SilentlyContinue) }
            $tmpF = $diskFile + '.part'
            [IO.File]::WriteAllBytes($tmpF, $bytes)
            Move-Item -LiteralPath $tmpF -Destination $diskFile -Force -ErrorAction SilentlyContinue
        } catch { }
        $script:CoverOnlineMem[$key] = $bytes
        return @{ Ok = $true; Data = $bytes; Key = $key }
    }
    if ($netError) {
        # сеть недоступна/ошибка - не запоминаем как "не найдено", повторим позже
        $script:CoverOnlineCooldownUntil = (Get-Date).AddSeconds(180)
        return @{ Ok = $false }
    }
    $script:CoverOnlineMem[$key] = $false
    return @{ Ok = $false }
}

function Get-CoverBytes {
    param([string]$Key, $Info)
    if ($script:CoverBytesCache.ContainsKey($Key)) {
        $c = $script:CoverBytesCache[$Key]
        if ($c -is [byte[]]) { return @{ Ok = $true; Data = $c } }
        return @{ Ok = $false }
    }
    $bytes = $null
    try {
        if ($Info.Kind -eq 'url') {
            $bytes = Get-VkHttpBytes -Url $Info.Url
        } elseif ($Info.Kind -eq 'file') {
            if ($script:CoverArtReady) { $bytes = [PsRadio.CoverReader]::ReadEmbedded($Info.Path) }
        }
    } catch { $bytes = $null }
    if ($null -ne $bytes -and $bytes.Length -gt 8) {
        if ($script:CoverBytesCache.Count -gt 80) { $script:CoverBytesCache = @{} }
        $script:CoverBytesCache[$Key] = $bytes
        return @{ Ok = $true; Data = $bytes }
    }
    $script:CoverBytesCache[$Key] = $false
    return @{ Ok = $false }
}

function Get-PlaceholderBitmap {
    param([int]$Seed)
    if (-not $script:CoverPlaceholderCache) { $script:CoverPlaceholderCache = @{} }
    if ($script:CoverPlaceholderCache.ContainsKey($Seed)) { return $script:CoverPlaceholderCache[$Seed] }
    $size = 128
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $pal = @(
        @(@(38, 46, 128), @(242, 126, 34), @(252, 232, 130), @(96, 190, 236), @(22, 24, 58)),
        @(@(10, 88, 82), @(200, 244, 210), @(250, 250, 250), @(240, 196, 64), @(10, 40, 50)),
        @(@(96, 22, 104), @(250, 172, 200), @(255, 255, 255), @(120, 200, 240), @(40, 12, 52))
    )
    $p = $pal[$Seed % 3]
    $rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
    $br = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, [System.Drawing.Color]::FromArgb(255, $p[0][0], $p[0][1], $p[0][2]), [System.Drawing.Color]::FromArgb(255, $p[1][0], $p[1][1], $p[1][2]), 45.0)
    $g.FillRectangle($br, $rect)
    # низкополигональные треугольники (больше полигонов)
    $polySets = @(
        @(@(0, 0), @(72, 0), @(0, 66)),
        @(@(128, 0), @(128, 78), @(56, 0)),
        @(@(128, 128), @(128, 56), @(50, 128)),
        @(@(0, 128), @(0, 68), @(66, 128)),
        @(@(64, 20), @(112, 52), @(40, 104))
    )
    $colors = @($p[3], $p[4], $p[2], $p[4], $p[3])
    $alphas = @(170, 150, 110, 150, 130)
    for ($i = 0; $i -lt $polySets.Count; $i++) {
        $pts = $polySets[$i]
        $c = $colors[$i]
        $ab = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb([int]$alphas[$i], [int]$c[0], [int]$c[1], [int]$c[2]))
        $pf = [System.Drawing.Point[]]::new($pts.Count)
        for ($k = 0; $k -lt $pts.Count; $k++) { $pf[$k] = [System.Drawing.Point]::new([int]$pts[$k][0], [int]$pts[$k][1]) }
        $g.FillPolygon($ab, $pf)
        $ab.Dispose()
    }
    # центральная фигура
    $b1 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, $p[2][0], $p[2][1], $p[2][2]))
    $b2 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, $p[4][0], $p[4][1], $p[4][2]))
    if ($Seed -ne 5) {
        $g.FillEllipse($b1, 24, 20, 80, 80)
        $g.FillEllipse($b2, 48, 44, 32, 32)
        $b3 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(120, 255, 255, 255))
        $hl = [System.Drawing.Point[]]::new(3)
        $hl[0] = [System.Drawing.Point]::new(34, 34); $hl[1] = [System.Drawing.Point]::new(66, 22); $hl[2] = [System.Drawing.Point]::new(44, 54)
        $g.FillPolygon($b3, $hl)
        $b3.Dispose()
    } else {
        for ($i = 0; $i -lt 6; $i++) { $hh = 22 + ($i * 17) % 58; $g.FillRectangle($b1, (14 + $i * 17), (100 - $hh), 11, $hh) }
        $b3 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(150, $p[3][0], $p[3][1], $p[3][2]))
        $tri = [System.Drawing.Point[]]::new(3)
        $tri[0] = [System.Drawing.Point]::new(8, 24); $tri[1] = [System.Drawing.Point]::new(46, 8); $tri[2] = [System.Drawing.Point]::new(30, 40)
        $g.FillPolygon($b3, $tri)
        $b3.Dispose()
    }
    $g.Dispose()
    $br.Dispose(); $b1.Dispose(); $b2.Dispose()
    $script:CoverPlaceholderCache[$Seed] = $bmp
    return $bmp
}

function Get-FallbackCoverFiles {
    # Обложки по умолчанию (папка Covers рядом со скриптом) - показываются, когда у трека нет своей обложки.
    if ($null -eq $script:CoverFallbackFiles) {
        $list = New-Object System.Collections.Generic.List[string]
        try {
            $dir = [string]$script:CoverFallbackDir
            if (-not $dir) { $dir = Join-Path $PSScriptRoot 'Covers' }
            if (Test-Path -LiteralPath $dir) {
                foreach ($f in (Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -match '^\.(jpg|jpeg|png|bmp|gif)$' } | Sort-Object Name)) { $list.Add($f.FullName) }
            }
        } catch { }
        $script:CoverFallbackFiles = @($list.ToArray())
    }
    return ,$script:CoverFallbackFiles
}

function Get-FallbackCoverIndex {
    param([string]$Key)
    $files = Get-FallbackCoverFiles
    if ($files.Count -le 0) { return 0 }
    if (-not $Key) { $Key = 'default' }
    $h = Get-ShortHash ([string]$Key)
    $n = [Convert]::ToUInt32($h.Substring(0, 8), 16)
    return [int]($n % [uint32]$files.Count)
}

function Get-FallbackCoverBitmap {
    # Растровая обложка по умолчанию для трека без обложки (стабильно выбирается по ключу трека).
    param([int]$Seed, [string]$Key)
    $files = Get-FallbackCoverFiles
    if ($files.Count -gt 0) {
        $idx = Get-FallbackCoverIndex -Key $Key
        if (-not $script:CoverFallbackCache) { $script:CoverFallbackCache = @{} }
        if ($script:CoverFallbackCache.ContainsKey($idx)) { return $script:CoverFallbackCache[$idx] }
        try {
            $bytes = [IO.File]::ReadAllBytes($files[$idx])
            $ms = New-Object System.IO.MemoryStream(, $bytes)
            $img = [System.Drawing.Image]::FromStream($ms)
            $bm = New-Object System.Drawing.Bitmap($img)
            $img.Dispose(); $ms.Dispose()
            $script:CoverFallbackCache[$idx] = $bm
            return $bm
        } catch { }
    }
    return (Get-PlaceholderBitmap -Seed $Seed)
}

function Get-WtConfiguredFontFace {
    # Шрифт активного профиля Windows Terminal (из settings.json). Пустая строка - настройки по умолчанию (Cascadia Mono).
    $file = ''
    try {
        $cands = @(
            (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'),
            (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json'),
            (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json'),
            (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\preview\settings.json')
        )
        foreach ($c in $cands) { if ($c -and (Test-Path -LiteralPath $c -PathType Leaf)) { $file = $c; break } }
    } catch { $file = '' }
    if (-not $file) { return '' }
    try {
        $raw = [IO.File]::ReadAllText($file, [Text.Encoding]::UTF8)
        $raw = [regex]::Replace($raw, '(?m)^\s*//.*$', '')
        $raw = [regex]::Replace($raw, '/\*.*?\*/', '', [Text.RegularExpressions.RegexOptions]::Singleline)
        $raw = [regex]::Replace($raw, ',(\s*[}\]])', '$1')
        $j = $raw | ConvertFrom-Json
        $def = ''
        try { if ($null -ne $j.PSObject.Properties['defaultProfile']) { $def = [string]$j.defaultProfile } } catch { }
        $defFace = ''; $defaultsFace = ''; $otherFaces = @()
        try {
            if ($null -ne $j.profiles -and $null -ne $j.profiles.PSObject.Properties['defaults'] -and $null -ne $j.profiles.defaults -and $null -ne $j.profiles.defaults.PSObject.Properties['font'] -and $null -ne $j.profiles.defaults.font -and $null -ne $j.profiles.defaults.font.PSObject.Properties['face']) {
                $defaultsFace = [string]$j.profiles.defaults.font.face
            }
        } catch { }
        try {
            if ($null -ne $j.profiles -and $null -ne $j.profiles.PSObject.Properties['list'] -and $null -ne $j.profiles.list) {
                foreach ($pr in @($j.profiles.list)) {
                    if ($null -eq $pr) { continue }
                    $face = ''
                    try { if ($null -ne $pr.PSObject.Properties['font'] -and $null -ne $pr.font -and $null -ne $pr.font.PSObject.Properties['face']) { $face = [string]$pr.font.face } } catch { $face = '' }
                    if (-not $face) { continue }
                    $g = ''; try { if ($null -ne $pr.PSObject.Properties['guid']) { $g = [string]$pr.guid } } catch { $g = '' }
                    if ($def -and $g -ieq $def) { $defFace = $face } else { $otherFaces += $face }
                }
            }
        } catch { }
        if ($defFace) { return $defFace }
        if ($defaultsFace) { return $defaultsFace }
        return ''
    } catch { return '' }
}

function Get-CoverGlyphMode {
    # Текущий режим отрисовки обложек: 'braille' (2x4 точки Брайля), 'quad' (квадранты 2x2) или 'half' (полублоки ▀▄█).
    $m = 'half'
    try { if ($script:CoverGlyphMode) { $m = [string]$script:CoverGlyphMode } } catch { }
    if ($m -ne 'braille' -and $m -ne 'quad') { $m = 'half' }
    return $m
}

function Initialize-CoverGlyphMode {
    # Выбирает максимально возможное разрешение обложек под текущий терминал и шрифт.
    #   Windows Terminal (Cascadia Mono по умолчанию) -> Брайль 2x4 (128x128+ пикселей);
    #   классическая консоль -> если шрифт Cascadia Mono установлен, временно переключаем консоль на него (на время работы
    #   плеера, при выходе возвращаем исходный шрифт) и включаем Брайль; иначе - безопасные полублоки ▀▄█.
    # Переменная RADIO_COVER_MODE=half|quad|braille задаёт режим вручную.
    $script:CoverGlyphMode = 'half'
    $script:CoverFontRestore = $null
    $force = ''
    try { $force = ([string]$env:RADIO_COVER_MODE).Trim().ToLowerInvariant() } catch { $force = '' }
    if ($force -eq 'half' -or $force -eq 'quad' -or $force -eq 'braille') { $script:CoverGlyphMode = $force; return }
    if ([string]$env:RADIO_QUAD_BLOCKS -eq '1') { $script:CoverGlyphMode = 'quad'; return }
    $vt = $false
    try { $vt = [bool]$script:VtImages } catch { $vt = $false }
    if (-not $vt) { return }
    if ($env:WT_SESSION) {
        $face = ''
        try { $face = [string](Get-WtConfiguredFontFace) } catch { $face = '' }
        if (-not $face -or $face -match '(?i)cascadia') { $script:CoverGlyphMode = 'braille' }
        return
    }
    # Классическая консоль (conhost)
    try {
        if (-not ('PsRadio.ConsoleFont' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace PsRadio {
    public static class ConsoleFont {
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        public struct CONSOLE_FONT_INFO_EX {
            public uint cbSize; public uint nFont; public short dwFontSizeX; public short dwFontSizeY;
            public uint FontFamily; public uint FontWeight;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string FaceName;
        }
        [DllImport("kernel32.dll", SetLastError = true)] private static extern IntPtr GetStdHandle(int nStdHandle);
        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] private static extern bool GetCurrentConsoleFontEx(IntPtr h, bool max, ref CONSOLE_FONT_INFO_EX f);
        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] private static extern bool SetCurrentConsoleFontEx(IntPtr h, bool max, ref CONSOLE_FONT_INFO_EX f);
        private static CONSOLE_FONT_INFO_EX Read() {
            CONSOLE_FONT_INFO_EX f = new CONSOLE_FONT_INFO_EX();
            f.cbSize = (uint)Marshal.SizeOf(typeof(CONSOLE_FONT_INFO_EX));
            GetCurrentConsoleFontEx(GetStdHandle(-11), false, ref f);
            return f;
        }
        public static string GetFaceName() {
            try { string s = Read().FaceName; return s == null ? "" : s; } catch { return ""; }
        }
        public static object GetState() { try { return Read(); } catch { return null; } }
        public static bool TrySetFont(string face) {
            try {
                CONSOLE_FONT_INFO_EX f = Read();
                f.FaceName = face; f.FontFamily = 54; f.FontWeight = 400;
                return SetCurrentConsoleFontEx(GetStdHandle(-11), false, ref f);
            } catch { return false; }
        }
        public static bool RestoreState(object state) {
            try {
                if (!(state is CONSOLE_FONT_INFO_EX)) return false;
                CONSOLE_FONT_INFO_EX f = (CONSOLE_FONT_INFO_EX)state;
                f.cbSize = (uint)Marshal.SizeOf(typeof(CONSOLE_FONT_INFO_EX));
                return SetCurrentConsoleFontEx(GetStdHandle(-11), false, ref f);
            } catch { return false; }
        }
    }
}
'@
        }
        $cur = ''
        try { $cur = [string][PsRadio.ConsoleFont]::GetFaceName() } catch { $cur = '' }
        if ($cur -match '(?i)cascadia') { $script:CoverGlyphMode = 'braille'; return }
        $fontFile = Join-Path $env:WINDIR 'Fonts\CascadiaMono.ttf'
        if (Test-Path -LiteralPath $fontFile -PathType Leaf) {
            $orig = $null
            try { $orig = [PsRadio.ConsoleFont]::GetState() } catch { $orig = $null }
            if ($null -ne $orig) {
                $ok = $false
                try { $ok = [bool][PsRadio.ConsoleFont]::TrySetFont('Cascadia Mono') } catch { $ok = $false }
                if ($ok) {
                    $now = ''
                    try { $now = [string][PsRadio.ConsoleFont]::GetFaceName() } catch { $now = '' }
                    if ($now -match '(?i)cascadia') { $script:CoverFontRestore = $orig; $script:CoverGlyphMode = 'braille'; return }
                    try { [void][PsRadio.ConsoleFont]::RestoreState($orig) } catch { }
                }
            }
        }
    } catch { }
}
function Test-CoverQuadBlocks {
    # Квадранты 2x2 (▖▗▘▙▚▛▜▝▞▟) есть не во всех консольных шрифтах (например, в Consolas их нет - рисуются как "?").
    # По умолчанию 3D-обложка рисуется безопасными полублоками ▀▄█; квадранты включаются RADIO_QUAD_BLOCKS=1.
    try { return ([string]$env:RADIO_QUAD_BLOCKS -eq '1') } catch { return $false }
}
function Get-CoverTexture {
    # Текстура обложки: "art" (и "3d") - полноцветная 1024x1024 максимального качества (24 бита, без палитры и дизеринга);
    # "ascii" - 160x160 с палитрой 64 цвета и дизерингом (так задумано для символьного стиля).
    param([string]$KeyBase, $Bmp, [string]$Kind)
    if (-not $script:CoverPixelCache) { $script:CoverPixelCache = @{} }
    $pk = "$KeyBase|$Kind|hq2"
    if ($script:CoverPixelCache.ContainsKey($pk)) { return $script:CoverPixelCache[$pk] }
    if ($Kind -eq '3d' -or $Kind -eq 'art' -or $Kind -eq 'cassette' -or $Kind -eq 'pixel') { $art = [PsRadio.CoverRenderer]::MakeCoverArt($Bmp, 1024, 1024) }
    elseif ($Kind -eq 'ascii') { $art = [PsRadio.CoverRenderer]::MakePixelArt($Bmp, 160, 64) }
    else { $art = [PsRadio.CoverRenderer]::MakeCoverArt($Bmp, 1024, 1024) }
    if ($script:CoverPixelCache.Count -gt 8) { $script:CoverPixelCache = @{} }
    $script:CoverPixelCache[$pk] = $art
    return $art
}

function Render-CoverSlabRows {
    # Стиль "3D-обложка": вращающаяся пиксельная плитка с видимой толщиной.
    # Режимы: braille (2x4 точки на знакоместо - максимальное разрешение), quad (квадранты 2x2), half (полублоки ▀▄█).
    param($Art, [int]$W, [int]$H, [int]$AngleStep = 0)
    $mode = Get-CoverGlyphMode
    if ($mode -eq 'braille') { $rows = [PsRadio.CoverRenderer]::RenderSlabBraille($Art, $W, $H, $AngleStep, 48) }
    elseif ($mode -eq 'quad') { $rows = [PsRadio.CoverRenderer]::RenderSlabHiRes($Art, $W, $H, $AngleStep, 48) }
    else { $rows = [PsRadio.CoverRenderer]::RenderSlab($Art, $W, $H, $AngleStep, 48) }
    return ,$rows
}

function Render-CoverPixelRows {
    # Стиль "арт" (запасной режим без Sixel): квадратная обложка на тёмном фоне.
    # Режимы: braille (2x4 точки на знакоместо - максимальное разрешение), quad (квадранты 2x2), half (полублоки ▀).
    param($Art, [int]$W, [int]$H)
    $mode = Get-CoverGlyphMode
    if ($mode -eq 'braille') { $rows = [PsRadio.CoverRenderer]::RenderPixelBraille($Art, $W, $H) }
    elseif ($mode -eq 'quad') { $rows = [PsRadio.CoverRenderer]::RenderPixelQuad($Art, $W, $H) }
    else { $rows = [PsRadio.CoverRenderer]::RenderPixel($Art, $W, $H) }
    return ,$rows
}

function Render-CoverAsciiRows {
    # Стиль "ASCII": обложка из цветных символов (текстура 160x160).
    param($Art, [int]$W, [int]$H)
    $rows = [PsRadio.CoverRenderer]::RenderAscii($Art, $W, $H)
    return ,$rows
}

function Get-CoverArtwork {
    # 1. встроенная обложка / обложка по URL (VK)
    # 2. если её нет - поиск обложки в интернете (iTunes / Deezer)
    # 3. иначе - одна из обложек по умолчанию из папки Covers (или процедурная заглушка)
    # Возвращает полноцветную текстуру для стиля "3d" / "art" / "ascii".
    param([string]$Style)
    $info = Get-CoverInfo
    $fbKey = ''
    if ($info.Kind -ne 'none') { $fbKey = [string]$info.Key }
    if ($info.Artist -or $info.Title) { $fbKey += '|' + [string]$info.Artist + '|' + [string]$info.Title }
    elseif ($info.Fallback) { $fbKey += '|' + [string]$info.Fallback }
    $fbIdx = Get-FallbackCoverIndex -Key $fbKey
    $bytes = $null
    $keyBase = 'ph|' + $info.Seed + '|fb' + $fbIdx
    if ($info.Kind -ne 'none') {
        $res = Get-CoverBytes -Key $info.Key -Info $info
        if ($res.Ok) {
            $bytes = $res.Data
            $keyBase = [string]$info.Key
        }
    }
    if ($null -eq $bytes -and $info.AllowOnline) {
        $ol = Get-OnlineCoverBytes -Info $info
        if ($ol.Ok) {
            $bytes = $ol.Data
            $keyBase = [string]$ol.Key
        }
    }
    $bmp = $null
    $ownBmp = $false
    $art = $null
    try {
        if ($null -ne $bytes) {
            try {
                $ms = New-Object System.IO.MemoryStream(, $bytes)
                $img = [System.Drawing.Image]::FromStream($ms)
                $bmp = New-Object System.Drawing.Bitmap($img)
                $img.Dispose(); $ms.Dispose()
                $ownBmp = $true
            } catch { $bmp = $null; $ownBmp = $false }
        }
        if ($null -eq $bmp) { $bmp = Get-FallbackCoverBitmap -Seed $info.Seed -Key $fbKey }
        $art = Get-CoverTexture -KeyBase $keyBase -Bmp $bmp -Kind $Style
    } catch {
        $art = $null
    } finally {
        if ($ownBmp -and $null -ne $bmp) { try { $bmp.Dispose() } catch { } }
    }
    return @{ Ok = ($null -ne $art); KeyBase = $keyBase; Art = $art; Kind = $Style }
}

function Initialize-SixelArt {
    # Проверяет поддержку Sixel (Windows Terminal 1.22+: DA1 содержит атрибут 4) и узнаёт размер знакоместа в пикселях
    # (CSI 18t - размер в символах, CSI 14t - размер окна в пикселях). Без поддержки HD-арт выключается, остаётся Брайль/полублоки.
    # RADIO_HD_ART=0 отключает HD-арт, RADIO_HD_ART=1 пробует включить даже вне Windows Terminal.
    $script:SixelReady = $false
    $script:CellW = 0.0
    $script:CellH = 0.0
    try {
        if (-not $script:VtImages) { return }
        $want = ''
        try { $want = ([string]$env:RADIO_HD_ART).Trim().ToLowerInvariant() } catch { $want = '' }
        if ($want -eq '0' -or $want -eq 'off') { return }
        $inWt = $false
        try { if ($env:WT_SESSION) { $inWt = $true } } catch { }
        if (-not $inWt -and $want -ne '1') { return }
        $esc = [string][char]27
        # DA1 ([c) - проверка Sixel (атрибут 4), CSI 18t/14t - размер знакомест, OSC 11 - цвет фона терминала.
        try { [Console]::Write($esc + '[c' + $esc + '[18t' + $esc + '[14t' + $esc + ']11;?' + $esc + '\') } catch { return }
        $sb = New-Object System.Text.StringBuilder
        $deadline = [DateTime]::UtcNow.AddMilliseconds(600)
        $rows = 0; $cols = 0; $pxW = 0; $pxH = 0; $sixelDa = $false; $bgOk = $false
        $bgR = 12; $bgG = 12; $bgB = 12
        while ([DateTime]::UtcNow -lt $deadline) {
            while ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                [void]$sb.Append($k.KeyChar)
            }
            $s = $sb.ToString()
            if ($s -match '\x1b\[\?([0-9;]+)c') {
                $attrs = @($Matches[1] -split ';')
                if ($attrs -contains '4') { $sixelDa = $true }
            }
            if ($s -match '\x1b\[8;(\d+);(\d+)t') { $rows = [int]$Matches[1]; $cols = [int]$Matches[2] }
            if ($s -match '\x1b\[4;(\d+);(\d+)t') { $pxH = [int]$Matches[1]; $pxW = [int]$Matches[2] }
            if ($s -match '\x1b\]11;rgb:([0-9a-fA-F]{1,4})/([0-9a-fA-F]{1,4})/([0-9a-fA-F]{1,4})') {
                $parts = @($Matches[1], $Matches[2], $Matches[3])
                $vals = @()
                foreach ($hp in $parts) {
                    $hv = [Convert]::ToInt32($hp, 16)
                    $mx = [Math]::Pow(16, $hp.Length) - 1
                    $vals += [int][Math]::Round($hv * 255.0 / $mx)
                }
                $bgR = $vals[0]; $bgG = $vals[1]; $bgB = $vals[2]
                $bgOk = $true
            }
            if ($sixelDa -and $rows -gt 0 -and $cols -gt 0 -and $pxW -gt 0 -and $pxH -gt 0 -and $bgOk) { break }
            Start-Sleep -Milliseconds 15
        }
        if ($sixelDa -and $rows -gt 0 -and $cols -gt 0 -and $pxW -gt 0 -and $pxH -gt 0) {
            $cw = $pxW / [double]$cols
            $ch = $pxH / [double]$rows
            if ($cw -ge 4.0 -and $cw -le 40.0 -and $ch -ge 8.0 -and $ch -le 80.0) {
                $script:CellW = $cw
                $script:CellH = $ch
                $script:BgR = $bgR
                $script:BgG = $bgG
                $script:BgB = $bgB
                $script:SixelReady = $true
            }
        }
    } catch { $script:SixelReady = $false }
}

function Get-CoverHdFrame {
    # HD-арт (Sixel) для стилей "3D-обложка" и "арт": настоящая пиксельная картинка без символьной сетки.
    # Возвращает строку с DCS-последовательностью Sixel (или $null, если HD-арт недоступен / стиль ASCII).
    param([int]$W, [int]$H, [string]$ForceStyle = '')
    if (-not $script:SixelReady -or -not $script:VtImages) { return $null }
    if ($W -lt 2 -or $H -lt 2) { return $null }
    $style = [string]$script:CoverStyle
    if ($ForceStyle) { $style = [string]$ForceStyle }
    if ($style -eq 'pixel' -or $style -eq 'cassette') { $style = 'art' }
    if ($style -ne '3d' -and $style -ne 'art') { return $null }
    $frame = 0
    if ($style -eq '3d' -and ($script:State -eq 'playing' -or $script:State -eq 'paused') -and ($script:CurrentSource -eq 'music' -or $script:CurrentSource -eq 'vk' -or $script:CurrentSource -eq 'yandex')) {
        try {
            $pos = [double]$script:Wmp.controls.currentPosition
            $frame = [int][Math]::Floor($pos * 6.0) % 48
            if ($frame -lt 0) { $frame = 0 }
        } catch { $frame = 0 }
    }
    $info = $null
    try { $info = Get-CoverArtwork -Style $style } catch { $info = $null }
    if ($null -eq $info -or -not $info.Ok) { return $null }
    $iw = [int][Math]::Round($W * $script:CellW)
    $ih = [int][Math]::Round($H * $script:CellH)
    if ($iw -lt 16 -or $ih -lt 16 -or $iw -gt 2000 -or $ih -gt 1400) { return $null }
    $ck = "$($info.KeyBase)|$style|$W|$H|$iw|$ih|$frame"
    if (-not $script:CoverSixelCache) { $script:CoverSixelCache = @{} }
    if ($script:CoverSixelCache.ContainsKey($ck)) { return $script:CoverSixelCache[$ck] }
    if (-not $script:CoverSixelPaletteCache) { $script:CoverSixelPaletteCache = @{} }
    $pk = "$($info.KeyBase)|$($info.Kind)|hq2|std"
    $pal = $null
    if ($script:CoverSixelPaletteCache.ContainsKey($pk)) { $pal = $script:CoverSixelPaletteCache[$pk] }
    if ($null -eq $pal) {
        try { $pal = [PsRadio.CoverRenderer]::BuildSixelPalette($info.Art) } catch { $pal = $null }
        if ($null -eq $pal) { return $null }
        if ($script:CoverSixelPaletteCache.Count -gt 24) { $script:CoverSixelPaletteCache = @{} }
        $script:CoverSixelPaletteCache[$pk] = $pal
    }
    $dcs = $null
    $br = [int]$script:BgR; $bg = [int]$script:BgG; $bb = [int]$script:BgB
    try {
        if ($style -eq '3d') { $dcs = [PsRadio.CoverRenderer]::RenderSlabSixel($pal, $info.Art, $frame, 48, $iw, $ih, $br, $bg, $bb) }
        else { $dcs = [PsRadio.CoverRenderer]::RenderArtSixel($pal, $info.Art, $iw, $ih, $br, $bg, $bb) }
    } catch { $dcs = $null }
    if (-not $dcs) { return $null }
    if ($script:CoverSixelCache.Count -gt 8) { $script:CoverSixelCache = @{} }
    $script:CoverSixelCache[$ck] = $dcs
    return $dcs
}

function Show-CoverHdFrame {
    # Рисует HD-кадр Sixel. Кадры непрозрачные (фон = цвет терминала), поэтому в том же прямоугольнике
    # новый кадр полностью заменяет старый без очистки - нет мерцания при вращении.
    param([int]$Top, [int]$Col, [int]$ClearX, [int]$ClearW, [int]$H, [string]$Dcs)
    $key = "$Top,$Col,$ClearX,$ClearW,$H"
    try {
        if ($script:CoverSixelRect -ne $key) {
            $old = $script:CoverSixelRectInfo
            if ($null -ne $old) {
                $oldBlank = ' ' * [int]$old.ClearW
                for ($i = 0; $i -lt [int]$old.H; $i++) {
                    try { [Console]::SetCursorPosition([int]$old.ClearX, [int]$old.Top + $i); [Console]::Write($oldBlank) } catch { }
                }
            }
            $blankRow = ' ' * $ClearW
            for ($i = 0; $i -lt $H; $i++) {
                try { [Console]::SetCursorPosition($ClearX, $Top + $i); [Console]::Write($blankRow) } catch { }
            }
        }
        [Console]::SetCursorPosition($Col, $Top)
        [Console]::Write($Dcs)
        [Console]::ResetColor()
        $script:CoverSixelRect = $key
        $script:CoverSixelRectInfo = @{ Top = $Top; ClearX = $ClearX; ClearW = $ClearW; H = $H }
    } catch { }
}

function Get-CoverDisplayRows {
    param([int]$W, [int]$H, [string]$ForceStyle = '')
    $style = [string]$script:CoverStyle
    if ($ForceStyle) { $style = [string]$ForceStyle }
    if ($style -eq 'pixel' -or $style -eq 'cassette') { $style = 'art' }
    if ($style -ne 'art' -and $style -ne 'ascii') { $style = '3d' }
    $angle = 0
    if ($style -eq '3d' -and ($script:State -eq 'playing' -or $script:State -eq 'paused') -and ($script:CurrentSource -eq 'music' -or $script:CurrentSource -eq 'vk' -or $script:CurrentSource -eq 'yandex')) {
        try {
            $pos = [double]$script:Wmp.controls.currentPosition
            $angle = [int][Math]::Floor($pos * 6.0) % 48
            if ($angle -lt 0) { $angle = 0 }
        } catch { $angle = 0 }
    }
    $artInfo = $null
    try { $artInfo = Get-CoverArtwork -Style $style } catch { $artInfo = $null }
    if ($null -eq $artInfo -or -not $artInfo.Ok) { return $null }
    $keyBase = [string]$artInfo.KeyBase
    $art = $artInfo.Art
    $modeTag = ''
    if ($style -ne 'ascii') {
        $gm = Get-CoverGlyphMode
        if ($gm -ne 'half') { $modeTag = '|m=' + $gm }
    }
    $ck = "$keyBase|$W|$H|$style|$angle$modeTag"
    if ($script:CoverRenderCache.ContainsKey($ck)) { return ,$script:CoverRenderCache[$ck] }
    $rows = $null
    try {
        if ($style -eq 'art') { $rows = Render-CoverPixelRows -Art $art -W $W -H $H }
        elseif ($style -eq 'ascii') { $rows = Render-CoverAsciiRows -Art $art -W $W -H $H }
        else { $rows = Render-CoverSlabRows -Art $art -W $W -H $H -AngleStep $angle }
    } catch { $rows = $null }
    if ($null -eq $rows) { return $null }
    if ($script:CoverRenderCache.Count -gt 200) { $script:CoverRenderCache = @{} }
    $script:CoverRenderCache[$ck] = $rows
    return ,$rows
}

function Get-RandomBarColor {
    # Случайный яркий цвет для заполненной части полосы прогресса (меняется каждые ~3 секунды).
    $now = Get-Date
    if (-not $script:BarColor -or -not $script:BarColorUntil -or $now -ge [DateTime]$script:BarColorUntil) {
        $pal = @('Cyan', 'Green', 'Yellow', 'Magenta', 'Red', 'White')
        $script:BarColor = $pal[(Get-Random -Minimum 0 -Maximum $pal.Count)]
        $script:BarColorUntil = $now.AddSeconds(3)
    }
    return [string]$script:BarColor
}

function Get-LeftSourceLabel {
    if ($script:CurrentSource -eq 'yandex') {
        if ($script:YandexWaveActive) { return 'ЯНДЕКС ВОЛНА ' }
        return 'ЯНДЕКС '
    }
    if ($script:CurrentSource -eq 'vk') {
        if ($script:WaveActive) { return 'VK ВОЛНА ' }
        return 'VK МУЗЫКА '
    }
    if ($script:CurrentSource -eq 'music') {
        if ($script:CurrentIndex -ge 0 -and $script:CurrentIndex -lt $script:Music.Count) {
            $ext = ([string]$script:Music[$script:CurrentIndex].Ext).TrimStart('.').ToUpperInvariant()
            if ($ext) { return $ext + ' ' }
        }
        return 'ПЛЕЙЛИСТ '
    }
    if ($script:Tab -eq 'vk') { return 'VK МУЗЫКА ' }
    if ($script:Tab -eq 'yandex') { return 'ЯНДЕКС МУЗЫКА ' }
    return 'ПЛЕЙЛИСТ '
}

function Draw-LeftPanel {
    param($Item, [int]$H)
    $lw = $script:DrawW
    $ch = [int][Math]::Floor($lw / 2)
    $maxCh = $H - 11
    if ($ch -gt $maxCh) { $ch = $maxCh }
    if ($ch -lt 4) { $ch = 4 }
    $cw = [Math]::Min($lw, 2 * $ch)
    $cxp = [int][Math]::Floor(($lw - $cw) / 2)
    $ansiRows = $null
    $hdFrame = $null
    if ($script:VtImages) {
        try { $hdFrame = Get-CoverHdFrame -W $cw -H $ch } catch { $hdFrame = $null }
        if ($null -eq $hdFrame) {
            try { $ansiRows = Get-CoverDisplayRows -W $cw -H $ch } catch { $ansiRows = $null }
        }
    }
    if ($hdFrame) {
        Show-CoverHdFrame -Top 2 -Col ($script:DrawX + $cxp) -ClearX $script:DrawX -ClearW $lw -H $ch -Dcs $hdFrame
    } elseif ($ansiRows) {
        $script:CoverSixelRect = ''
        $script:CoverSixelRectInfo = $null
        $padL = ' ' * $cxp
        $padR = ' ' * ($lw - $cxp - $cw)
        for ($i = 0; $i -lt $ch; $i++) {
            if ($i -ge $ansiRows.Count) { break }
            try {
                [Console]::SetCursorPosition($script:DrawX, 2 + $i)
                [Console]::Write($padL + $ansiRows[$i] + $padR)
            } catch { }
        }
        try { [Console]::ResetColor() } catch { }
    } else {
        $script:CoverSixelRect = ''
        $script:CoverSixelRectInfo = $null
        # Текстовая заглушка (если терминал не поддерживает VT/картинки)
        $midRow = [int]($ch / 2)
        $dot = [string][char]0x00B7
        $phLabel = ' ' + $dot + ' МУЗЫКА ' + $dot + ' '
        for ($i = 0; $i -lt $ch; $i++) {
            if ($i -eq $midRow) {
                $pc = [int][Math]::Floor(($lw - $phLabel.Length) / 2)
                if ($pc -lt 0) { $pc = 0 }
                $phRow = ('░' * $pc) + $phLabel + ('░' * [Math]::Max(0, $lw - $pc - $phLabel.Length))
                Write-Cell (2 + $i) $phRow 'Cyan'
            }
            else { Write-Cell (2 + $i) ('░' * $lw) 'DarkGray' }
        }
    }
    # пустая строка под обложкой
    Write-Cell (2 + $ch) '' 'Gray'
    # название
    $title = ''
    if ($Item) { $title = [string]$Item.Name }
    if (-not $title) { $title = '-' }
    $innerW = $lw - 2
    if ($innerW -lt 4) { $innerW = 4 }
    $maxTitle = $lw - 4
    if ($maxTitle -lt 4) { $maxTitle = 4 }
    $titleText = $title
    if ($titleText.Length -gt $maxTitle) {
        if ($maxTitle -gt 3) { $titleText = $titleText.Substring(0, $maxTitle - 3) + '...' } else { $titleText = $titleText.Substring(0, $maxTitle) }
    }
    $titleRow = 2 + $ch + 1
    Write-Cell $titleRow (' ' + [string][char]0x00B7 + ' ' + $titleText) 'White'
    $barRow = $titleRow + 1
    $timeRow = $titleRow + 2
    # прогресс
    $pos = 0.0
    $dur = 0.0
    $liveActive = $false
    $active = ($script:State -eq 'playing' -or $script:State -eq 'paused' -or $script:State -eq 'buffering')
    if ($active) {
        try { $pos = [double]$script:Wmp.controls.currentPosition } catch { $pos = 0.0 }
        if ($script:CurrentSource -eq 'music' -or $script:CurrentSource -eq 'vk' -or $script:CurrentSource -eq 'yandex') {
            $dur = [double]$script:TrackDuration
            if ($dur -le 0) { try { $dur = [double]$script:Wmp.currentMedia.duration } catch { $dur = 0.0 } }
        } elseif ($script:CurrentSource -eq 'radio') {
            $liveActive = $true
        }
    }
    $bw = $innerW
    if ($bw -lt 4) { $bw = 4 }
    $srcLabel = Get-LeftSourceLabel
    if ($liveActive) {
        $idxm = 0
        if ($bw -gt 1) { $idxm = [int][Math]::Floor(($pos % 60.0) / 60.0 * $bw) }
        if ($idxm -ge $bw) { $idxm = $bw - 1 }
        if ($idxm -lt 0) { $idxm = 0 }
        $segs = @(
            @{ T = (' ' + ('#' * ($idxm + 1))); F = 'Yellow'; B = '' },
            @{ T = (('-' * ($bw - $idxm - 1)) + ' '); F = 'DarkGray'; B = '' }
        )
        Write-Segments $barRow $segs
        $timeText = ' эфир ' + (Format-Time $pos)
    } else {
        $filled = 0
        if ($dur -gt 0 -and $pos -gt 0) {
            $filled = [int][Math]::Round([Math]::Min(1.0, $pos / $dur) * $bw)
            if ($filled -lt 0) { $filled = 0 }
            if ($filled -gt $bw) { $filled = $bw }
        }
        $segs = @(
            @{ T = (' ' + ('#' * $filled)); F = (Get-RandomBarColor); B = '' },
            @{ T = (('-' * ($bw - $filled)) + ' '); F = 'DarkGray'; B = '' }
        )
        Write-Segments $barRow $segs
        if ($dur -gt 0) { $timeText = ' ' + (Format-Time $pos) + ' / ' + (Format-Time $dur) }
        else { $timeText = ' --:-- / --:--' }
    }
    Write-Segments $timeRow @(@{ T = $timeText; F = 'Yellow'; B = '' }) $srcLabel
    $styleRow = $timeRow + 1
    $styleName = '3D-обложка'
    $csName = [string]$script:CoverStyle
    if ($csName -eq 'art' -or $csName -eq 'pixel' -or $csName -eq 'cassette') { $styleName = 'арт' }
    elseif ($csName -eq 'ascii') { $styleName = 'ASCII' }
    Write-Cell $styleRow (' обложка: ' + $styleName + ' (C)') 'DarkGray'
    for ($rr = $styleRow + 1; $rr -le $H - 5; $rr++) { Write-Cell $rr '' 'Gray' }
}

function Write-Cell {
    param(
        [int]$Row,
        [string]$Text,
        [string]$Fg = 'Gray',
        [string]$Bg = ''
    )
    if ($Row -lt 0 -or $Row -ge $script:DrawH) { return }
    $w = $script:DrawW
    if ($null -eq $Text) { $Text = '' }
    $Text = $Text -replace "[`r`n`t]", ' '
    if ($Text.Length -gt $w) { $Text = $Text.Substring(0, $w) } else { $Text = $Text.PadRight($w) }
    # Во время изменения размера окна консоль может быть меньше кэшированных размеров:
    # ошибка позиционирования/записи не должна ронять плеер, просто пропускаем кадр.
    try {
        [Console]::SetCursorPosition($script:DrawX, $Row)
        [Console]::ForegroundColor = [ConsoleColor]$Fg
        if ($Bg) { [Console]::BackgroundColor = [ConsoleColor]$Bg }
        [Console]::Write($Text)
        [Console]::ResetColor()
    } catch {
        try { [Console]::ResetColor() } catch { }
    }
}

function Get-DisplayItem {
    # Играющий элемент, а если сейчас ничего не играет - выбранный на активной вкладке.
    $src = $script:Tab
    $idx = $script:CursorIndex
    if ((Test-PlaybackActive) -and $script:CurrentSource) {
        $src = $script:CurrentSource
        $idx = $script:CurrentIndex
    }
    if ($src -eq 'vk') {
        if ($script:WaveActive -and $script:WaveTrack) {
            $v = $script:WaveTrack
            $tag = ''
            if ($v.Duration -gt 0) { $tag = Format-Time ([double]$v.Duration) }
            return @{ Source = 'vk'; Index = -1; Name = $v.Name; Tag = $tag; Wave = $true }
        }
        if ($idx -ge 0 -and $idx -lt $script:Vk.Count) {
            $v = $script:Vk[$idx]
            $tag = ''
            if ($v.Duration -gt 0) { $tag = Format-Time ([double]$v.Duration) }
            return @{ Source = 'vk'; Index = $idx; Name = $v.Name; Tag = $tag }
        }
        return @{ Source = 'vk'; Index = -1; Name = ''; Tag = '' }
    }
    if ($src -eq 'yandex') {
        if ($script:YandexWaveActive -and $script:YandexWaveTrack) {
            $v = $script:YandexWaveTrack
            $tag = ''
            if ($v.Duration -gt 0) { $tag = Format-Time ([double]$v.Duration) }
            return @{ Source = 'yandex'; Index = -1; Name = $v.Name; Tag = $tag; Wave = $true }
        }
        if ($null -ne $script:Yandex -and $idx -ge 0 -and $idx -lt $script:Yandex.Count) {
            $v = $script:Yandex[$idx]
            $tag = ''
            if ($v.Duration -gt 0) { $tag = Format-Time ([double]$v.Duration) }
            return @{ Source = 'yandex'; Index = $idx; Name = $v.Name; Tag = $tag }
        }
        return @{ Source = 'yandex'; Index = -1; Name = ''; Tag = '' }
    }
    if ($src -eq 'music') {
        if ($idx -ge 0 -and $idx -lt $script:Music.Count) {
            $t = $script:Music[$idx]
            return @{ Source = 'music'; Index = $idx; Name = $t.Name; Tag = $t.Ext }
        }
        return @{ Source = 'music'; Index = -1; Name = ''; Tag = '' }
    }
    return @{ Source = 'music'; Index = -1; Name = ''; Tag = '' }
}

function Write-Segments {
    param(
        [int]$Row,
        [object[]]$Segments,
        [string]$Right = ''
    )
    if ($Row -lt 0 -or $Row -ge $script:DrawH) { return }
    $w = $script:DrawW
    $leftLen = 0
    foreach ($s in $Segments) { $leftLen += ([string]$s.T).Length }
    $rightText = ''
    if ($Right -and ($leftLen + $Right.Length + 1 -le $w)) { $rightText = $Right }
    try {
        [Console]::SetCursorPosition($script:DrawX, $Row)
        $col = 0
        foreach ($s in $Segments) {
            $t = [string]$s.T
            $t = $t -replace "[`r`n`t]", ' '
            if ($col + $t.Length -gt $w) { $t = $t.Substring(0, [Math]::Max(0, $w - $col)) }
            if ($t.Length -gt 0) {
                [Console]::ForegroundColor = [ConsoleColor]$s.F
                if ($s.B) { [Console]::BackgroundColor = [ConsoleColor]$s.B }
                [Console]::Write($t)
                $col += $t.Length
            }
            [Console]::ResetColor()
        }
        $spaces = $w - $col - $rightText.Length
        if ($spaces -gt 0) {
            [Console]::Write(' ' * $spaces)
            $col += $spaces
        }
        if ($rightText) {
            [Console]::ForegroundColor = [ConsoleColor]::DarkGray
            [Console]::Write($rightText)
            $col += $rightText.Length
            [Console]::ResetColor()
        }
        if ($col -lt $w) { [Console]::Write(' ' * ($w - $col)) }
        [Console]::ResetColor()
    } catch {
        try { [Console]::ResetColor() } catch { }
    }
}

function Write-HelpRow {
    # Строка подсказок внизу: каждая группа "клавиша - действие" рисуется своим пастельным цветом (ANSI truecolor).
    param([int]$Row, [string]$Text)
    if ($Row -lt 0 -or $Row -ge $script:DrawH) { return }
    $w = $script:DrawW
    if ($null -eq $Text) { $Text = '' }
    $Text = $Text -replace "[`r`n`t]", ' '
    if ($Text.Length -gt $w) { $Text = $Text.Substring(0, $w) } else { $Text = $Text.PadRight($w) }
    if ($null -eq $script:HelpPastel -or @($script:HelpPastel).Count -lt 12) {
        $script:HelpPastel = @(
            @(255, 170, 180), @(255, 200, 150), @(255, 238, 160), @(188, 244, 170),
            @(160, 236, 220), @(160, 208, 255), @(188, 184, 255), @(226, 174, 255),
            @(255, 176, 220), @(236, 224, 160), @(255, 160, 140), @(170, 246, 196)
        )
    }
    $segs = @($Text -split '\|')
    $nCol = @($script:HelpPastel).Count
    $rowOff = ([Math]::Abs($Row) * 3) % $nCol
    if ($script:VtEnabled) {
        try {
            $esc = [string][char]27
            $sb = New-Object System.Text.StringBuilder
            for ($i = 0; $i -lt $segs.Count; $i++) {
                $seg = [string]$segs[$i]
                if ($i -gt 0) { [void]$sb.Append($esc + '[38;2;112;114;132m|') }
                if (-not $seg) { continue }
                $keyLen = -1
                $ci = $seg.IndexOf(':')
                if ($ci -gt 0) { $keyLen = $ci }
                else { $di = $seg.IndexOf('-'); if ($di -gt 0) { $keyLen = $di } }
                if ($keyLen -lt 0) { $keyPart = $seg; $restPart = '' }
                else { $keyPart = $seg.Substring(0, $keyLen); $restPart = $seg.Substring($keyLen) }
                $col = $script:HelpPastel[($i + $rowOff) % $nCol]
                $kr = [int]$col[0]; $kg = [int]$col[1]; $kb = [int]$col[2]
                $dr = [int][Math]::Round($kr * 0.88); $dg = [int][Math]::Round($kg * 0.88); $db = [int][Math]::Round($kb * 0.88)
                [void]$sb.Append($esc + '[0;1;38;2;' + $kr + ';' + $kg + ';' + $kb + 'm' + $keyPart)
                if ($restPart) { [void]$sb.Append($esc + '[0;38;2;' + $dr + ';' + $dg + ';' + $db + 'm' + $restPart) }
                [void]$sb.Append($esc + '[0m')
            }
            [Console]::SetCursorPosition($script:DrawX, $Row)
            [Console]::Write($sb.ToString())
            [Console]::ResetColor()
            return
        } catch {
            try { [Console]::ResetColor() } catch { }
        }
    }
    # Без VT: те же группы палитрой из 16 цветов консоли.
    $pal16 = @('Cyan', 'Yellow', 'Green', 'Magenta', 'Gray', 'White')
    try {
        [Console]::SetCursorPosition($script:DrawX, $Row)
        [Console]::ResetColor()
        for ($i = 0; $i -lt $segs.Count; $i++) {
            $seg = [string]$segs[$i]
            if ($i -gt 0) { [Console]::ForegroundColor = [ConsoleColor]::DarkGray; [Console]::Write('|') }
            if (-not $seg) { continue }
            [Console]::ForegroundColor = [ConsoleColor]$pal16[($i + $rowOff) % $pal16.Count]
            [Console]::Write($seg)
        }
        [Console]::ResetColor()
    } catch {
        try { [Console]::ResetColor() } catch { }
        Write-Cell $Row $Text 'Gray'
    }
}
function Get-HelpLines {
    param([bool]$IsMusic, [bool]$IsVk, [bool]$IsYandex = $false)
    if ($IsYandex) {
        return @(
            ' F: поиск | W: волна | Enter: играть | <-/->: трек | B: плейлисты | E: повтор | Z: микс',
            ' K: вход | Пробел-пауза | S-стоп | M-тихо | R-сначала | C-стиль | L-текст | F1: справка | T/Q'
        )
    }
    if ($IsMusic) {
        return @(
            ' Enter: играть | <-/->: трек | +/-: громкость | E: повтор | Z: микс | C-стиль | L-текст',
            ' O: папка | F5 | Tab: вкладка | Пробел-пауза | S-стоп | M-тихо | R-сначала | F1: справка | T/Q'
        )
    }
    if ($IsVk) {
        return @(
            ' W: волна | Enter: играть | <-/->: трек | F: поиск | B: плейлисты | E: повтор | Z: микс',
            ' K: вход | Пробел-пауза | S-стоп | M-тихо | F5 | Tab | C-стиль | L-текст | F1: справка | T/Q'
        )
    }
    return @(
        ' Enter: играть | <-/->: трек | +/-: громкость | E: повтор | Z: микс | C-стиль | L-текст',
        ' O: папка | F5 | Tab: вкладка | Пробел-пауза | S-стоп | M-тихо | R-сначала | F1: справка | T/Q'
    )
}
# ============================== Окно плейлистов (VK / Яндекс Музыка) ==============================

function Get-PlaylistsTabName {
    if ($script:PlaylistsTab -eq 'vk') { return 'VK Музыка' }
    if ($script:PlaylistsTab -eq 'yandex') { return 'Яндекс Музыка' }
    return ''
}

function Get-PlaylistsItems {
    # Пункты окна плейлистов: первый - возврат к основному списку, дальше - плейлисты пользователя.
    $items = [System.Collections.Generic.List[object]]::new()
    if ($script:PlaylistsTab -eq 'vk') {
        $ownN = 0; try { if ($null -ne $script:VkOwnList) { $ownN = $script:VkOwnList.Count } } catch { }
        $items.Add(@{ IsMain = $true; Title = 'Мой список VK (все треки)'; Count = $ownN; Ref = $null; Tab = 'vk' })
        if ($script:VkPlaylistsLoaded) {
            try { foreach ($pl in $script:VkPlaylists) { $items.Add(@{ IsMain = $false; Title = [string]$pl.Title; Count = [int]$pl.Count; Ref = $pl; Tab = 'vk' }) } } catch { }
        }
    } elseif ($script:PlaylistsTab -eq 'yandex') {
        $sn = 0; try { if ($null -ne $script:YandexSearchList) { $sn = $script:YandexSearchList.Count } } catch { }
        $mainTitle = 'Мой список (поиск / волна)'
        if ($script:YandexQuery) { $mainTitle = 'Результаты поиска: ' + [string]$script:YandexQuery }
        $items.Add(@{ IsMain = $true; Title = $mainTitle; Count = $sn; Ref = $null; Tab = 'yandex' })
        if ($script:YandexPlaylistsLoaded) {
            try { foreach ($pl in $script:YandexPlaylists) { $items.Add(@{ IsMain = $false; Title = [string]$pl.Title; Count = [int]$pl.Count; Ref = $pl; Tab = 'yandex' }) } } catch { }
        }
    }
    return ,$items
}

function Get-PlaylistsLoadingFlag {
    if ($script:PlaylistsTab -eq 'vk') { return [bool]$script:VkPlaylistsLoading }
    if ($script:PlaylistsTab -eq 'yandex') { return [bool]$script:YandexPlaylistsLoading }
    return $false
}

function Get-PlaylistsErrorText {
    if ($script:PlaylistsTab -eq 'vk') { return [string]$script:VkPlaylistsError }
    if ($script:PlaylistsTab -eq 'yandex') { return [string]$script:YandexPlaylistsError }
    return ''
}

function Get-PlaylistsHasToken {
    if ($script:PlaylistsTab -eq 'vk') { return [bool]$script:VkToken }
    if ($script:PlaylistsTab -eq 'yandex') { return [bool](Get-YandexToken) }
    return $false
}

function Find-PlaylistsActiveIndex {
    param($Items)
    if ($null -eq $Items) { return 0 }
    try {
        if ($script:PlaylistsTab -eq 'vk' -and $null -ne $script:VkPlaylistActive) {
            $aid = [string]$script:VkPlaylistActive.Id; $aoid = [string]$script:VkPlaylistActive.OwnerId
            for ($i = 1; $i -lt $Items.Count; $i++) { $r = $Items[$i].Ref; if ($null -ne $r -and [string]$r.Id -eq $aid -and [string]$r.OwnerId -eq $aoid) { return $i } }
        } elseif ($script:PlaylistsTab -eq 'yandex' -and $null -ne $script:YandexPlaylistActive) {
            $ak = [string]$script:YandexPlaylistActive.Kind
            for ($i = 1; $i -lt $Items.Count; $i++) { $r = $Items[$i].Ref; if ($null -ne $r -and [string]$r.Kind -eq $ak) { return $i } }
        }
    } catch { }
    return 0
}

function Get-PlaylistsPageSize {
    $h = 24
    try { $h = [Math]::Max(1, [Console]::WindowHeight) } catch { $h = 24 }
    return [Math]::Max(1, $h - 6)
}

function Invoke-OpenPlaylists {
    # Открывает (или закрывает) отдельное окно плейлистов на вкладках VK Музыка и Яндекс Музыка (клавиша B).
    if ($script:PlaylistsOpen) { Close-PlaylistsWindow; return }
    if ($script:Tab -ne 'vk' -and $script:Tab -ne 'yandex') {
        Set-Message 'Плейлисты доступны на вкладках VK Музыка и Яндекс Музыка (клавиша Tab).' -DurationSeconds 3
        return
    }
    $script:InputBuffer = ''
    $script:PlaylistsOpen = $true
    $script:PlaylistsTab = $script:Tab
    $script:PlaylistsCursor = 0
    $script:PlaylistsTop = 0
    $script:RedrawRequested = $true
    $items = Get-PlaylistsItems
    $script:PlaylistsCursor = Find-PlaylistsActiveIndex $items
    # Показываем окно сразу (с надписью "Загрузка..."), затем подгружаем список плейлистов, если нужно.
    try { Draw-PlaylistsScreen } catch { }
    if ($script:PlaylistsTab -eq 'vk') { Load-VkPlaylists } else { Load-YandexPlaylists }
    $items = Get-PlaylistsItems
    $idx = Find-PlaylistsActiveIndex $items
    if ($idx -gt 0 -and $script:PlaylistsCursor -eq 0) { $script:PlaylistsCursor = $idx }
    if ($script:PlaylistsCursor -lt 0 -or $script:PlaylistsCursor -ge $items.Count) { $script:PlaylistsCursor = 0 }
    $script:RedrawRequested = $true
}

function Close-PlaylistsWindow {
    $script:PlaylistsOpen = $false
    $script:RedrawRequested = $true
    if ($script:LyricsMode) { $script:LyricsNeedClear = $true }
}

function Move-PlaylistsCursor {
    param([int]$Delta)
    $items = Get-PlaylistsItems
    $cnt = $items.Count
    if ($cnt -le 0) { $script:PlaylistsCursor = 0; return }
    $c = $script:PlaylistsCursor + $Delta
    while ($c -lt 0) { $c += $cnt }
    while ($c -ge $cnt) { $c -= $cnt }
    $script:PlaylistsCursor = $c
    $script:RedrawRequested = $true
}

function Invoke-PlaylistsKey {
    # Клавиши окна плейлистов: стрелки - выбор, Enter - открыть, F5 - обновить, Esc/B - закрыть.
    param([System.ConsoleKeyInfo]$Key)
    $k = $Key.Key
    $ch = ''
    try { $ch = ([string]$Key.KeyChar).ToLowerInvariant() } catch { $ch = '' }
    if ($k -eq [ConsoleKey]::F1 -or $ch -eq '?') { Show-KeyHelp; return }
    if ($k -eq [ConsoleKey]::Escape -or $ch -eq 'b' -or $ch -eq 'и') { Close-PlaylistsWindow; return }
    if ($k -eq [ConsoleKey]::UpArrow) { Move-PlaylistsCursor -1; return }
    if ($k -eq [ConsoleKey]::DownArrow) { Move-PlaylistsCursor 1; return }
    if ($k -eq [ConsoleKey]::PageUp) { Move-PlaylistsCursor (-(Get-PlaylistsPageSize)); return }
    if ($k -eq [ConsoleKey]::PageDown) { Move-PlaylistsCursor (Get-PlaylistsPageSize); return }
    if ($k -eq [ConsoleKey]::F5) {
        $script:RedrawRequested = $true
        if ($script:PlaylistsTab -eq 'vk') {
            if ($script:VkToken) { Load-VkPlaylists -Force }
            else { $script:VkPlaylistsError = 'Вход в VK не выполнен: нажмите K и вставьте токен.'; $script:VkPlaylistsLoaded = $false }
        } else {
            if (Get-YandexToken) { Load-YandexPlaylists -Force }
            else { $script:YandexPlaylistsError = 'Нужен токен Яндекс Музыки: нажмите K и вставьте токен (или введите "код").'; $script:YandexPlaylistsLoaded = $false }
        }
        $items = Get-PlaylistsItems
        if ($script:PlaylistsCursor -ge $items.Count) { $script:PlaylistsCursor = [Math]::Max(0, $items.Count - 1) }
        $script:RedrawRequested = $true
        return
    }
    if ($k -eq [ConsoleKey]::Enter) {
        if ((Get-PlaylistsLoadingFlag)) { return }
        $items = Get-PlaylistsItems
        if ($script:PlaylistsCursor -lt 0 -or $script:PlaylistsCursor -ge $items.Count) { return }
        $it = $items[$script:PlaylistsCursor]
        $tab = [string]$script:PlaylistsTab
        if ($it.IsMain) {
            $script:PlaylistsOpen = $false
            $script:RedrawRequested = $true
            if ($tab -eq 'vk') { Show-VkMainList } else { Show-YandexMainList }
            return
        }
        $script:PlaylistsOpen = $false
        $script:RedrawRequested = $true
        if ($script:LyricsMode) { $script:LyricsNeedClear = $true }
        if ($tab -eq 'vk') { [void](Load-VkPlaylistTracks -Playlist $it.Ref) }
        else { [void](Load-YandexPlaylistTracks -Playlist $it.Ref) }
        return
    }
}

function Get-PlaylistsViewSignature {
    if (-not $script:PlaylistsOpen) { return '' }
    $items = Get-PlaylistsItems
    $cnt = 0; $names = ''
    try {
        $cnt = $items.Count
        if ($cnt -gt 0) {
            $a = [Math]::Max(0, $script:PlaylistsCursor - 2); $b = [Math]::Min($cnt - 1, $script:PlaylistsCursor + 2)
            $names = (@($items[$a..$b] | ForEach-Object { [string]$_.Title + ':' + [string]$_.Count }) -join '~')
        }
    } catch { }
    $si = Get-StatusInfo
    $activeTitle = ''
    try {
        if ($script:PlaylistsTab -eq 'vk' -and $null -ne $script:VkPlaylistActive) { $activeTitle = [string]$script:VkPlaylistActive.Title }
        elseif ($script:PlaylistsTab -eq 'yandex' -and $null -ne $script:YandexPlaylistActive) { $activeTitle = [string]$script:YandexPlaylistActive.Title }
    } catch { }
    $parts = @($script:PlaylistsTab, $cnt, $names, $script:PlaylistsCursor, $script:PlaylistsTop, [bool]$script:VkPlaylistsLoading, [bool]$script:YandexPlaylistsLoading, [bool]$script:VkPlaylistsLoaded, [bool]$script:YandexPlaylistsLoaded, [string]$script:VkPlaylistsError, [string]$script:YandexPlaylistsError, $activeTitle, (Get-PlaylistsHasToken), $si.Text, [string]$script:Message, [string]$script:MessageIsError, [bool]$script:VkPlaylistLoading, [bool]$script:YandexPlaylistLoading)
    try { $parts += [int]([Console]::WindowWidth - 1); $parts += [int][Console]::WindowHeight } catch { }
    return ($parts -join '|')
}

function Draw-PlaylistsScreen {
    # Отдельное окно «Ваши плейлисты» (VK Музыка / Яндекс Музыка) на весь экран консоли.
    $winW = 0; $winH = 0
    try { $winW = [Console]::WindowWidth; $winH = [Console]::WindowHeight } catch { return }
    if ($winW -lt 1 -or $winH -lt 1) { return }
    $w = [Math]::Max(20, $winW - 1)
    $h = [Math]::Max(1, $winH)
    if ($winW -ne $script:LastWinW -or $winH -ne $script:LastWinH) {
        $script:LastWinW = $winW; $script:LastWinH = $winH
        try { [Console]::Clear() } catch { }
    }
    $script:DrawX = 0; $script:DrawW = $w; $script:DrawH = $h
    for ($r = 0; $r -lt $h; $r++) { Write-Cell $r '' 'Gray' }
    $tabName = Get-PlaylistsTabName
    $loading = Get-PlaylistsLoadingFlag
    $errText = Get-PlaylistsErrorText
    $hasToken = Get-PlaylistsHasToken
    $items = Get-PlaylistsItems
    $sep = '─' * $w
    Write-Cell 0 (' Плейлисты - ' + $tabName) 'White'
    if ($h -ge 2) { Write-Cell 1 $sep 'DarkGray' }
    $listTop = 3
    $listH = [Math]::Max(1, $h - 6)
    if ($h -ge 3) { Write-Cell 2 ' Выберите плейлист: стрелки вверх/вниз, Enter - открыть. Первый пункт - вернуться к основному списку.' 'Gray' }
    if ($loading) {
        if ($h -gt $listTop) { Write-Cell $listTop ' Загрузка плейлистов...' 'Yellow' }
    } elseif ($errText) {
        $maxW = [Math]::Max(20, $w - 4)
        $pos = 0; $row = $listTop
        while ($pos -lt $errText.Length -and $row -le ($listTop + $listH - 1)) {
            $len = [Math]::Min($maxW, $errText.Length - $pos)
            Write-Cell $row ('   ' + $errText.Substring($pos, $len)) 'Red'
            $pos += $len; $row++
        }
        if ($row -le ($listTop + $listH - 1) -and $items.Count -gt 0) {
            $it = $items[0]
            $line = "   > 1. $($it.Title)"
            if ($it.Count -gt 0) { $line += "  [треков: $($it.Count)]" }
            Write-Cell $row $line 'White' 'DarkGray'
        }
    } elseif (-not $hasToken) {
        $hint = ' Нужен токен VK: нажмите K и вставьте токен.'
        if ($script:PlaylistsTab -eq 'yandex') { $hint = ' Нужен токен Яндекс Музыки: нажмите K (можно ввести "код" для входа по коду).' }
        if ($h -gt $listTop) { Write-Cell $listTop $hint 'Yellow' }
        if (($listTop + 1) -lt $h -and $items.Count -gt 0) {
            $it = $items[0]
            $line = "   > 1. $($it.Title)"
            if ($it.Count -gt 0) { $line += "  [треков: $($it.Count)]" }
            Write-Cell ($listTop + 1) $line 'White' 'DarkGray'
        }
    } else {
        $cnt = $items.Count
        if ($script:PlaylistsCursor -lt 0) { $script:PlaylistsCursor = 0 }
        if ($script:PlaylistsCursor -ge $cnt) { $script:PlaylistsCursor = [Math]::Max(0, $cnt - 1) }
        if ($script:PlaylistsCursor -lt $script:PlaylistsTop) { $script:PlaylistsTop = $script:PlaylistsCursor }
        if ($script:PlaylistsCursor -ge ($script:PlaylistsTop + $listH)) { $script:PlaylistsTop = $script:PlaylistsCursor - $listH + 1 }
        $maxTop = [Math]::Max(0, $cnt - $listH)
        if ($script:PlaylistsTop -gt $maxTop) { $script:PlaylistsTop = $maxTop }
        if ($script:PlaylistsTop -lt 0) { $script:PlaylistsTop = 0 }
        $activeIdx = Find-PlaylistsActiveIndex $items
        for ($r = 0; $r -lt $listH; $r++) {
            $idx = $script:PlaylistsTop + $r
            $row = $listTop + $r
            if ($idx -ge $cnt) { Write-Cell $row '' 'Gray'; continue }
            $it = $items[$idx]
            $isCur = ($idx -eq $script:PlaylistsCursor)
            $marker = ' '; if ($isCur) { $marker = '>' }
            $line = " $marker $($idx + 1). $($it.Title)"
            if ($it.IsMain) { if ($it.Count -gt 0) { $line += "  [треков: $($it.Count)]" } }
            else {
                if ($it.Count -gt 0) { $line += "  [треков: $($it.Count)]" } else { $line += '  [пусто]' }
                if ($idx -eq $activeIdx) { $line += '  *' }
            }
            if ($isCur) { Write-Cell $row $line 'White' 'DarkGray' }
            elseif ($idx -eq $activeIdx -and -not $it.IsMain) { Write-Cell $row $line 'Yellow' }
            elseif ($it.IsMain) { Write-Cell $row $line 'Cyan' }
            else { Write-Cell $row $line 'Gray' }
        }
        if ($cnt -gt $listH -and $h -ge 3) {
            $from = $script:PlaylistsTop + 1; $to = [Math]::Min($cnt, $script:PlaylistsTop + $listH)
            Write-Cell 2 (" Плейлисты ($from-$to из $cnt). Выберите плейлист: стрелки вверх/вниз, Enter - открыть.") 'Gray'
        }
    }
    if ($h -ge 4) { Write-Cell ($h - 3) $sep 'DarkGray' }
    if ($h -ge 3) { Write-HelpRow ($h - 2) ' Вверх/Вниз: выбор | Enter: открыть | F5: обновить | Esc: закрыть | B: закрыть' }
    if ($h -ge 2) {
        $si = Get-StatusInfo
        $script:DrawX = 0; $script:DrawW = $w; $script:DrawH = $h
        Write-Cell ($h - 1) $si.Text $si.Color
    }
    $script:DrawX = 0; $script:DrawW = $w
}
function Draw-ListPanel {
    param($StationLine, $NowLine, $VolText, $VolColor, $Si, [bool]$IsMusic, [bool]$IsVk, [int]$H, [bool]$IsYandex = $false)
    # Содержимое основной панели (строки 2..H-5) в текущем окне DrawX/DrawW.
    $w = $script:DrawW
    $sep = '─' * $w
    $listTopRow = 7
    $listHeight = $H - 11
    $count = Get-ActiveCount
    if ($count -gt 0) {
        if ($script:CursorIndex -lt $script:ListTop) { Set-ListTop $script:CursorIndex }
        if ($script:CursorIndex -ge $script:ListTop + $listHeight) { Set-ListTop ($script:CursorIndex - $listHeight + 1) }
        $maxTop = [Math]::Max(0, $count - $listHeight)
        if ($script:ListTop -gt $maxTop) { Set-ListTop $maxTop }
        if ($script:ListTop -lt 0) { Set-ListTop 0 }
    } else {
        Set-ListTop 0
    }
    Write-Cell 2 $StationLine 'White'
    Write-Cell 3 $NowLine 'Yellow'
    Write-Cell 4 $VolText $VolColor
    Write-Cell 5 $sep 'DarkGray'
    $playingNow = ($script:State -eq 'playing' -or $script:State -eq 'starting' -or $script:State -eq 'buffering' -or $script:State -eq 'paused' -or $script:State -eq 'reconnecting')
    if ($IsMusic) {
        if ($count -eq 0) {
            Write-Cell 6 '' 'Gray'
            $emptyLines = @(
                @(' Плейлист пуст.', 'Yellow'),
                @(' Положите аудиофайлы (.mp3, .wav, .wma, .m4a, .aac, .flac) в папку:', 'White'),
                @(" $($script:MusicFolder)", 'Cyan'),
                @(' Подпапки тоже просматриваются, новые файлы подхватываются автоматически.', 'Gray'),
                @(' O - открыть папку в Проводнике | F5 - обновить список', 'Gray')
            )
            for ($r = 0; $r -lt $listHeight; $r++) {
                if ($r -lt $emptyLines.Count) { Write-Cell ($listTopRow + $r) $emptyLines[$r][0] $emptyLines[$r][1] }
                else { Write-Cell ($listTopRow + $r) '' 'Gray' }
            }
        } else {
            if ($count -gt $listHeight) {
                $from = $script:ListTop + 1
                $to = [Math]::Min($count, $script:ListTop + $listHeight)
                $caption = " Плейлист ($from-$to из $count)  папка: $($script:MusicFolder)"
            } else {
                $caption = " Плейлист ($count)  папка: $($script:MusicFolder)"
            }
            Write-Cell 6 $caption 'DarkGray'
            for ($r = 0; $r -lt $listHeight; $r++) {
                $idx = $script:ListTop + $r
                $row = $listTopRow + $r
                if ($idx -ge $count) { Write-Cell $row '' 'Gray'; continue }
                $t = $script:Music[$idx]
                $isCurrent = ($script:CurrentSource -eq 'music' -and $idx -eq $script:CurrentIndex)
                $isCursor = ($idx -eq $script:CursorIndex)
                $active = $isCurrent -and $playingNow
                $marker = ' '
                if ($isCursor) { $marker = '>' }
                $line = " {0} {1,2}. {2}  [{3}]" -f $marker, ($idx + 1), $t.Name, $t.Ext
                if ($active) {
                    if ($script:State -eq 'paused') { Write-Cell $row $line 'Yellow' 'DarkCyan' }
                    else { Write-Cell $row $line 'White' 'DarkCyan' }
                } elseif ($isCursor) {
                    Write-Cell $row $line 'White' 'DarkGray'
                } else {
                    Write-Cell $row $line 'Gray'
                }
            }
        }
    } elseif ($IsVk) {
        if (-not $script:VkToken) {
            Write-Cell 6 '' 'Gray'
            $info = [System.Collections.Generic.List[object]]::new()
            $info.Add(@(' VK Музыка: вход не выполнен.', 'Yellow'))
            $info.Add(@(' Нужен токен VK с правом audio (ваш API key).', 'White'))
            $info.Add(@(' 1. Откройте в браузере ссылку (целиком она есть в файле VK-README.txt):', 'Gray'))
            $chunk = [Math]::Max(24, $w - 5)
            $u = [string]$script:VkAuthUrl
            $up = 0
            while ($up -lt $u.Length) {
                $ulen = [Math]::Min($chunk, $u.Length - $up)
                $info.Add(@(('    ' + $u.Substring($up, $ulen)), 'Cyan'))
                $up += $ulen
            }
            $info.Add(@(' 2. Разрешите доступ и скопируйте из адресной строки значение', 'Gray'))
            $info.Add(@('    access_token=... (всё до знака &).', 'Gray'))
            $info.Add(@(' 3. Нажмите K и вставьте токен (он сохранится в vk-token.txt).', 'Gray'))
            $info.Add(@(' Не подошёл токен? Вторая ссылка (клиент Маруся) - в VK-README.txt.', 'Gray'))
            for ($r = 0; $r -lt $listHeight; $r++) {
                if ($r -lt $info.Count) { Write-Cell ($listTopRow + $r) $info[$r][0] $info[$r][1] }
                else { Write-Cell ($listTopRow + $r) '' 'Gray' }
            }
        } elseif ($count -eq 0) {
            $vkBaseN0 = 0; if ($null -ne $script:VkBaseList) { $vkBaseN0 = $script:VkBaseList.Count }
            $vkPlTitle0 = ''; if ($null -ne $script:VkPlaylistActive) { $vkPlTitle0 = [string]$script:VkPlaylistActive.Title }
            $vkCap0 = ''
            if ($script:VkFilter) { $vkCap0 = " VK Музыка (0 из $vkBaseN0):  поиск: " + '"' + $script:VkFilter + '"' }
            elseif ($vkPlTitle0) { $vkCap0 = " VK Музыка (0):  плейлист: $vkPlTitle0" }
            Write-Cell 6 $vkCap0 'DarkGray'
            $info = [System.Collections.Generic.List[object]]::new()
            if ($script:VkFilter -and $vkBaseN0 -gt 0) {
                $info.Add(@((' VK: по запросу "' + $script:VkFilter + '" ничего не найдено.'), 'Yellow'))
                $info.Add(@(' F - изменить запрос (пустой ввод - сбросить фильтр).', 'Gray'))
                $info.Add(@(' F5 - обновить список, B - плейлисты.', 'Gray'))
            } elseif ($vkPlTitle0 -and -not $script:VkError) {
                $info.Add(@((' Плейлист "' + $vkPlTitle0 + '" пуст.'), 'Yellow'))
                $info.Add(@(' B - выбрать другой плейлист, F5 - обновить.', 'Gray'))
            } elseif ($script:VkError) {
                $info.Add(@(' Не удалось загрузить список VK:', 'Red'))
                $chunkW = [Math]::Max(24, $w - 3)
                $errText = [string]$script:VkError
                $ep = 0
                while ($ep -lt $errText.Length) {
                    $elen = [Math]::Min($chunkW, $errText.Length - $ep)
                    $info.Add(@(('  ' + $errText.Substring($ep, $elen)), 'Red'))
                    $ep += $elen
                }
                $info.Add(@('  F5 или R - повторить загрузку, K - сменить токен.', 'White'))
            } else {
                $info.Add(@(' В вашем списке VK нет аудио.', 'Yellow'))
                $info.Add(@(' Добавьте музыку в VK или нажмите F5, чтобы обновить список.', 'Gray'))
                $info.Add(@(' K - сменить аккаунт (токен).', 'Gray'))
            }
            for ($r = 0; $r -lt $listHeight; $r++) {
                if ($r -lt $info.Count) { Write-Cell ($listTopRow + $r) $info[$r][0] $info[$r][1] }
                else { Write-Cell ($listTopRow + $r) '' 'Gray' }
            }
        } else {
            $vkBaseN = 0; if ($null -ne $script:VkBaseList) { $vkBaseN = $script:VkBaseList.Count }
            $vkPlTitle = ''; if ($null -ne $script:VkPlaylistActive) { $vkPlTitle = [string]$script:VkPlaylistActive.Title }
            if ($count -gt $listHeight) {
                $from = $script:ListTop + 1
                $to = [Math]::Min($count, $script:ListTop + $listHeight)
                $vkRange = "$from-$to из $count"
            } else {
                $vkRange = "$count"
            }
            if ($script:VkFilter) {
                $caption = " VK Музыка ($count из $vkBaseN):"
                if ($vkPlTitle) { $caption += '  ' + $vkPlTitle }
                $caption += '  ["' + $script:VkFilter + '"]'
            } else {
                $caption = " VK Музыка ($vkRange):"
                if ($vkPlTitle) { $caption += '  плейлист: ' + $vkPlTitle }
            }
            if ($script:WaveActive) {
                if ($script:WaveSource -eq 'own') { $caption += '  [волна: мои треки]' }
                else { $caption += '  [волна: рекомендации VK]' }
            }
            Write-Cell 6 $caption 'DarkGray'
            for ($r = 0; $r -lt $listHeight; $r++) {
                $idx = $script:ListTop + $r
                $row = $listTopRow + $r
                if ($idx -ge $count) { Write-Cell $row '' 'Gray'; continue }
                $v = $script:Vk[$idx]
                $isCurrent = ($script:CurrentSource -eq 'vk' -and -not $script:WaveActive -and $idx -eq $script:CurrentIndex)
                $isCursor = ($idx -eq $script:CursorIndex)
                $active = $isCurrent -and $playingNow
                $marker = ' '
                if ($isCursor) { $marker = '>' }
                $line = " {0} {1,2}. {2}" -f $marker, ($idx + 1), $v.Name
                if ($v.Duration -gt 0) { $line += '  [' + (Format-Time ([double]$v.Duration)) + ']' }
                if ($active) {
                    if ($script:State -eq 'paused') { Write-Cell $row $line 'Yellow' 'DarkCyan' }
                    else { Write-Cell $row $line 'White' 'DarkCyan' }
                } elseif ($isCursor) {
                    Write-Cell $row $line 'White' 'DarkGray'
                } else {
                    Write-Cell $row $line 'Gray'
                }
            }
        }
    } elseif ($IsYandex) {
        if ($script:YandexSearching) {
            Write-Cell 6 '' 'Gray'
            $info = [System.Collections.Generic.List[object]]::new()
            $info.Add(@(' Поиск в Яндекс Музыке...', 'Yellow'))
            $info.Add(@(" Запрос: $($script:YandexQuery)", 'White'))
            for ($r = 0; $r -lt $listHeight; $r++) {
                if ($r -lt $info.Count) { Write-Cell ($listTopRow + $r) $info[$r][0] $info[$r][1] }
                else { Write-Cell ($listTopRow + $r) '' 'Gray' }
            }
        } elseif ($count -eq 0) {
            $yaPlTitle0 = ''; if ($null -ne $script:YandexPlaylistActive) { $yaPlTitle0 = [string]$script:YandexPlaylistActive.Title }
            $yaCap0 = ''
            if ($yaPlTitle0) { $yaCap0 = " Яндекс Музыка (0):  плейлист: $yaPlTitle0" }
            Write-Cell 6 $yaCap0 'DarkGray'
            $info = [System.Collections.Generic.List[object]]::new()
            if ($yaPlTitle0 -and -not $script:YandexError) {
                $info.Add(@((' В плейлисте "' + $yaPlTitle0 + '" нет треков.'), 'Yellow'))
                $info.Add(@(' B - выбрать другой плейлист, F5 - обновить.', 'Gray'))
            } elseif ($script:YandexError) {
                $info.Add(@(' Не удалось выполнить поиск в Яндекс Музыке:', 'Red'))
                $chunkW = [Math]::Max(24, $w - 3)
                $errText = [string]$script:YandexError
                $ep = 0
                while ($ep -lt $errText.Length) {
                    $elen = [Math]::Min($chunkW, $errText.Length - $ep)
                    $info.Add(@(('  ' + $errText.Substring($ep, $elen)), 'Red'))
                    $ep += $elen
                }
                $info.Add(@(' K - токен Яндекс Музыки (YANDEX-README.txt), F5 - повторить.', 'White'))
                $info.Add(@(' F - изменить запрос. Поиск без токена - только превью.', 'Gray'))
            } elseif ($script:YandexSearched -and $script:YandexQuery) {
                $info.Add(@(" По запросу «$($script:YandexQuery)» в Яндекс Музыке ничего не найдено.", 'Yellow'))
                $info.Add(@(' F - изменить запрос, F5 - повторить поиск.', 'Gray'))
            } elseif (-not (Get-YandexToken)) {
                $info.Add(@(' Яндекс Музыка: поиск треков и "Моя волна".', 'Yellow'))
                $info.Add(@(' Нажмите K и вставьте токен (как получить - YANDEX-README.txt).', 'White'))
                $info.Add(@(' Без токена работает поиск с 30-секундными превью (F).', 'Gray'))
                $info.Add(@(' С токеном доступны полные треки и "Моя волна" (W).', 'Gray'))
            } else {
                $info.Add(@(' Яндекс Музыка: поиск треков и "Моя волна".', 'Yellow'))
                $info.Add(@(' Нажмите F (или /) и введите запрос, например: "Кино группа крови".', 'White'))
                $info.Add(@(' W - "Моя волна": бесконечная персональная подборка треков.', 'Gray'))
                $info.Add(@(' Enter - играть выбранный, номер + Enter - по номеру, K - токен.', 'Gray'))
                $info.Add(@(' Треки сохраняются в кэш и играют через проигрыватель Windows.', 'Gray'))
            }
            for ($r = 0; $r -lt $listHeight; $r++) {
                if ($r -lt $info.Count) { Write-Cell ($listTopRow + $r) $info[$r][0] $info[$r][1] }
                else { Write-Cell ($listTopRow + $r) '' 'Gray' }
            }
        } else {
            $yaPlTitle = ''; if ($null -ne $script:YandexPlaylistActive) { $yaPlTitle = [string]$script:YandexPlaylistActive.Title }
            if ($count -gt $listHeight) {
                $from = $script:ListTop + 1
                $to = [Math]::Min($count, $script:ListTop + $listHeight)
                $yaRange = "$from-$to из $count"
            } else {
                $yaRange = "$count"
            }
            if ($yaPlTitle) { $caption = " Яндекс Музыка ($yaRange):  плейлист: $yaPlTitle" }
            elseif ($script:YandexLikesLoaded -and -not $script:YandexQuery) { $caption = " Яндекс Музыка ($yaRange):  мне нравится" }
            else { $caption = " Яндекс Музыка ($yaRange):  запрос: $($script:YandexQuery)" }
            if ($script:YandexWaveActive) { $caption += '  [волна]' }
            Write-Cell 6 $caption 'DarkGray'
            for ($r = 0; $r -lt $listHeight; $r++) {
                $idx = $script:ListTop + $r
                $row = $listTopRow + $r
                if ($idx -ge $count) { Write-Cell $row '' 'Gray'; continue }
                $v = $script:Yandex[$idx]
                $isCurrent = ($script:CurrentSource -eq 'yandex' -and -not $script:YandexWaveActive -and $idx -eq $script:CurrentIndex)
                $isCursor = ($idx -eq $script:CursorIndex)
                $active = $isCurrent -and $playingNow
                $marker = ' '
                if ($isCursor) { $marker = '>' }
                $line = " {0} {1,2}. {2}" -f $marker, ($idx + 1), $v.Name
                if ($v.Duration -gt 0) { $line += '  [' + (Format-Time ([double]$v.Duration)) + ']' }
                if ($active) {
                    if ($script:State -eq 'paused') { Write-Cell $row $line 'Yellow' 'DarkCyan' }
                    else { Write-Cell $row $line 'White' 'DarkCyan' }
                } elseif ($isCursor) {
                    Write-Cell $row $line 'White' 'DarkGray'
                } else {
                    Write-Cell $row $line 'Gray'
                }
            }
        }
    }
}

# ============================== Режим текста песни (L) ==============================

# ============================== Повтор и перемешивание (E / Z) ==============================

function Get-RepeatModeLabel {
    switch ([string]$script:RepeatMode) {
        'one' { return 'Повтор: один текущий трек' }
        'off' { return 'Повтор выключен' }
        default { return 'Повтор: весь список' }
    }
}

function Invoke-RepeatCycle {
    # Переключает режим повтора по кругу: весь список -> один текущий трек -> повтор выключен.
    $cur = [string]$script:RepeatMode
    if ($cur -eq 'all') {
        $script:RepeatMode = 'one'
        Set-Message 'Повтор: один текущий трек (E - переключить).' -DurationSeconds 3
    } elseif ($cur -eq 'one') {
        $script:RepeatMode = 'off'
        Set-Message 'Повтор выключен (E - переключить).' -DurationSeconds 3
    } else {
        $script:RepeatMode = 'all'
        Set-Message 'Повтор: весь список (E - переключить).' -DurationSeconds 3
    }
    $script:RedrawRequested = $true
}

function Invoke-ShuffleToggle {
    # Включает/выключает перемешивание: следующие треки выбираются случайно, без повторов, пока не прозвучат все.
    $script:ShuffleMode = -not [bool]$script:ShuffleMode
    Reset-ShuffleState
    if ($script:ShuffleMode) { Set-Message 'Перемешивание: треки играют вперемешку (Z - выключить).' -DurationSeconds 3 }
    else { Set-Message 'Перемешивание выключено (Z - включить).' -DurationSeconds 3 }
    $script:RedrawRequested = $true
}

function Reset-ShuffleState {
    $script:ShuffleBags = @{}
    $script:ShuffleHistory = @{}
}

function Get-ShuffleNextIndex {
    # Случайный следующий индекс без повторов, пока не пройдут все треки (метод «мешка»).
    # -Auto: при выключенном повторе (RepeatMode = 'off') после прохода всех треков возвращает -1 (конец списка).
    param([string]$Tag, [int]$Count, [int]$Current, [switch]$Auto)
    if ($Count -le 1) { return 0 }
    if ($null -eq $script:ShuffleBags) { $script:ShuffleBags = @{} }
    if ($null -eq $script:ShuffleHistory) { $script:ShuffleHistory = @{} }
    $entry = $script:ShuffleBags[$Tag]
    $bag = $null
    $sameCycle = $false
    if ($null -ne $entry -and [int]$entry.Count -eq $Count) { $bag = $entry.Bag; $sameCycle = $true }
    else { $script:ShuffleHistory[$Tag] = New-Object System.Collections.Generic.List[int] }
    if ($null -eq $bag -or $bag.Count -eq 0) {
        # Мешок опустел: все треки текущего круга уже сыграны. Без повтора - останавливаемся.
        if ($Auto -and $sameCycle -and [string]$script:RepeatMode -eq 'off') { return -1 }
        $bag = New-Object System.Collections.Generic.List[int]
        for ($i = 0; $i -lt $Count; $i++) { if ($i -ne $Current) { $bag.Add($i) } }
        if ($bag.Count -eq 0) { $bag.Add(0) }
        for ($i = $bag.Count - 1; $i -gt 0; $i--) {
            $j = Get-Random -Minimum 0 -Maximum ($i + 1)
            $tmp = $bag[$i]; $bag[$i] = $bag[$j]; $bag[$j] = $tmp
        }
    }
    $pick = [int]$bag[$bag.Count - 1]
    $bag.RemoveAt($bag.Count - 1)
    $script:ShuffleBags[$Tag] = @{ Count = $Count; Bag = $bag }
    $hist = $script:ShuffleHistory[$Tag]
    if ($null -eq $hist) { $hist = New-Object System.Collections.Generic.List[int]; $script:ShuffleHistory[$Tag] = $hist }
    if ($Current -ge 0 -and $Current -lt $Count) { $hist.Add($Current) }
    return $pick
}

function Get-ShufflePrevIndex {
    # Предыдущий трек при перемешивании: из истории уже сыгранных, иначе случайный.
    param([string]$Tag, [int]$Count, [int]$Current)
    if ($Count -le 1) { return 0 }
    $hist = $null
    if ($null -ne $script:ShuffleHistory) { $hist = $script:ShuffleHistory[$Tag] }
    if ($null -ne $hist) {
        while ($hist.Count -gt 0) {
            $prev = [int]$hist[$hist.Count - 1]
            $hist.RemoveAt($hist.Count - 1)
            if ($prev -ge 0 -and $prev -lt $Count -and $prev -ne $Current) { return $prev }
        }
    }
    return (Get-ShuffleNextIndex -Tag $Tag -Count $Count -Current $Current)
}

function Complete-ListEnd {
    # Конец списка при выключенном повторе: останавливаем воспроизведение.
    $now = Get-Date
    try { $script:Wmp.controls.stop() } catch { }
    try { $script:Wmp.close() } catch { }
    Stop-Icy
    $script:State = 'stopped'
    $script:StateSince = $now
    $script:PlayStartedAt = $now
    $script:ReconnectAt = $null
    $script:WaveSkipAt = $null
    $script:WaveFailStreak = 0
    Set-Message 'Конец списка: повтор выключен (E - включить повтор).' -DurationSeconds 4
}

function Get-ModeBadgeText {
    # Короткие значки режимов для правого верхнего угла ("Повт:все | Микс").
    $parts = @()
    $rm = [string]$script:RepeatMode
    if ($rm -eq 'one') { $parts += 'Повт:1' }
    elseif ($rm -eq 'off') { $parts += 'Повт:выкл' }
    elseif ($rm -eq 'all') { $parts += 'Повт:все' }
    if ($script:ShuffleMode) { $parts += 'Микс' }
    return ($parts -join ' | ')
}
function Invoke-LyricsToggle {
    $script:LyricsMode = -not $script:LyricsMode
    if ($script:LyricsMode) {
        $script:LyricsNeedClear = $true
        $script:LyricsLastCoverTick = -1
        Set-Message 'Режим текста: L или Esc - вернуться в плеер.' -DurationSeconds 3
    } else {
        Set-Message 'Обычный режим.' -DurationSeconds 2
    }
    $script:RedrawRequested = $true
}

function ConvertFrom-LyricsText {
    # Разбирает текст песни: LRC с метками времени [mm:ss.xx] (offset, несколько меток в строке) или обычный текст.
    param([string]$Raw, [string]$Source = '')
    $res = @{ Lines = @(); Times = @(); Timed = $false; Source = $Source }
    if (-not $Raw) { return $res }
    $text = $Raw.Replace("`r`n", "`n").Replace("`r", "`n")
    $lines = New-Object System.Collections.Generic.List[string]
    $times = New-Object System.Collections.Generic.List[double]
    $plain = New-Object System.Collections.Generic.List[string]
    $offset = 0.0
    $timedCount = 0
    foreach ($rawLine in $text.Split("`n")) {
        $line = $rawLine.Trim()
        if (-not $line) { continue }
        if ($line -match '^\[offset:\s*([+-]?\d+)\s*\]$') { $offset = [double]$Matches[1] / 1000.0; continue }
        if ($line -match '^\[(ar|ti|al|by|re|ve|length|tool):') { continue }
        if ($line -match '^\d+\]?$') { continue }
        if ($line -match '^\[(\d{1,3}):(\d{1,2})(?:[\.:](\d{1,3}))?\]') {
            $rest = $line
            $found = New-Object System.Collections.Generic.List[double]
            while ($true) {
                $mm = [regex]::Match($rest, '^\[(\d{1,3}):(\d{1,2})(?:[\.:](\d{1,3}))?\]\s*')
                if (-not $mm.Success) { break }
                $min = [int]$mm.Groups[1].Value
                $sec = [int]$mm.Groups[2].Value
                $frac = 0.0
                if ($mm.Groups[3].Success) {
                    $fr = $mm.Groups[3].Value
                    if ($fr.Length -eq 1) { $frac = [int]$fr / 10.0 }
                    elseif ($fr.Length -eq 2) { $frac = [int]$fr / 100.0 }
                    else { $frac = [int]$fr / 1000.0 }
                }
                $found.Add($min * 60.0 + $sec + $frac)
                $rest = $rest.Substring($mm.Length)
            }
            $lyr = $rest.Trim()
            foreach ($tm in $found) { $lines.Add($lyr); $times.Add($tm + $offset); $timedCount++ }
        } else {
            $plain.Add($line)
        }
    }
    if ($timedCount -gt 0) {
        $arr = New-Object System.Collections.Generic.List[object]
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i]) { $arr.Add([pscustomobject]@{ T = [double]$times[$i]; S = [string]$lines[$i] }) }
        }
        if ($arr.Count -gt 0) {
            $sorted = @($arr | Sort-Object T)
            $res.Timed = $true
            $res.Times = @($sorted | ForEach-Object { [double]$_.T })
            $res.Lines = @($sorted | ForEach-Object { [string]$_.S })
        }
    }
    if (-not $res.Timed) {
        $pl = New-Object System.Collections.Generic.List[string]
        foreach ($p in $plain) { $pl.Add($p) }
        $res.Lines = @($pl.ToArray())
        $res.Times = @()
    }
    if (-not $res.Source) { $res.Source = 'text' }
    return $res
}

function Get-LyricsForFile {
    # Текст песни для файла: встроенный в теги (ID3v2 USLT / TXXX, FLAC LYRICS) или рядом лежащий .lrc / .txt.
    param([string]$Path)
    $empty = @{ Lines = @(); Times = @(); Timed = $false; Source = '' }
    if (-not $Path) { return $empty }
    $raw = ''
    $src = ''
    if ($script:CoverArtReady) {
        try { $raw = [string][PsRadio.CoverReader]::ReadLyrics($Path) } catch { $raw = '' }
    }
    if ($raw) { $src = 'tags' }
    if (-not $raw) {
        try {
            $dir = [IO.Path]::GetDirectoryName($Path)
            $name = [IO.Path]::GetFileNameWithoutExtension($Path)
            foreach ($ext in @('.lrc', '.txt')) {
                $cand = Join-Path $dir ($name + $ext)
                if (Test-Path -LiteralPath $cand) {
                    $txt = [IO.File]::ReadAllText($cand, [Text.Encoding]::UTF8)
                    if ($txt) { $raw = $txt; $src = $ext.TrimStart('.'); break }
                }
            }
        } catch { $raw = '' }
    }
    if (-not $raw) { return $empty }
    return ConvertFrom-LyricsText -Raw $raw -Source $src
}

function Get-LyricsMeta {
    # Исполнитель, название и длительность текущего трека - для поиска текста в интернете.
    $res = @{ Artist = ''; Title = ''; Duration = 0.0 }
    if ($script:CurrentSource -eq 'yandex') {
        $t = Get-YandexActiveTrack
        if ($t) {
            if ($null -ne $t.PSObject.Properties['Artist']) { $res.Artist = ([string]$t.Artist).Trim() }
            if ($null -ne $t.PSObject.Properties['Title']) { $res.Title = ([string]$t.Title).Trim() }
            if ($null -ne $t.PSObject.Properties['Duration'] -and $t.Duration) { $res.Duration = [double]$t.Duration }
        }
        return $res
    }
    if ($script:CurrentSource -eq 'vk') {
        $t = Get-VkActiveTrack
        if ($t) {
            if ($null -ne $t.PSObject.Properties['Artist']) { $res.Artist = ([string]$t.Artist).Trim() }
            if ($null -ne $t.PSObject.Properties['Title']) { $res.Title = ([string]$t.Title).Trim() }
            if ($null -ne $t.PSObject.Properties['Duration'] -and $t.Duration) { $res.Duration = [double]$t.Duration }
        }
        return $res
    }
    if ($script:CurrentSource -eq 'music') {
        $idx = [int]$script:CurrentIndex
        if ($idx -ge 0 -and $idx -lt $script:Music.Count) {
            $tr = $script:Music[$idx]
            $p = [string]$tr.Path
            $tags = Get-CoverTags -Path $p
            if ($tags) {
                $res.Artist = ([string]$tags.Artist).Trim()
                $res.Title = ([string]$tags.Title).Trim()
            }
            if (-not $res.Artist -or -not $res.Title) {
                $base = [string]$tr.Name
                $slash = $base.LastIndexOf('\')
                if ($slash -ge 0) { $base = $base.Substring($slash + 1) }
                $dash = $base.IndexOf(' - ')
                if ($dash -gt 0) {
                    if (-not $res.Artist) { $res.Artist = $base.Substring(0, $dash).Trim() }
                    if (-not $res.Title) { $res.Title = $base.Substring($dash + 3).Trim() }
                }
            }
            if ($script:TrackDuration -gt 0) { $res.Duration = [double]$script:TrackDuration }
        }
        return $res
    }
    if ($script:CurrentSource -eq 'radio') {
        $icy = [string]$script:IcyTitle
        if ($icy) {
            $dash = $icy.IndexOf(' - ')
            if ($dash -gt 0) {
                $res.Artist = $icy.Substring(0, $dash).Trim()
                $res.Title = $icy.Substring($dash + 3).Trim()
            }
        }
    }
    return $res
}

function Get-OnlineLyrics {
    # Поиск текста песни в интернете (LRCLIB API: syncedLyrics / plainLyrics). Кэш в памяти и на диске.
    param([string]$Artist, [string]$Title, [double]$Duration = 0.0)
    $none = @{ Ok = $false; Raw = ''; Retry = $false }
    $a = ([string]$Artist).Trim()
    $t = ([string]$Title).Trim()
    if (-not $a -or -not $t) { return $none }
    $base = [string]$script:LyricsApiBase
    if (-not $base) { $base = 'https://lrclib.net/api' }
    $key = 'q:' + (Get-ShortHash (($a + '|' + $t).ToLowerInvariant()))
    if (-not $script:LyricsOnlineMem) { $script:LyricsOnlineMem = @{} }
    if ($script:LyricsOnlineMem.ContainsKey($key)) {
        $m = $script:LyricsOnlineMem[$key]
        if ($m -is [string] -and $m) { return @{ Ok = $true; Raw = $m; Retry = $false } }
        return $none
    }
    if (-not $script:LyricsOnlineCacheDir) { $script:LyricsOnlineCacheDir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioLyricsCache' }
    $disk = Join-Path $script:LyricsOnlineCacheDir ($key.Substring(2) + '.lyr')
    try {
        if (Test-Path -LiteralPath $disk) {
            $txt = [IO.File]::ReadAllText($disk, [Text.Encoding]::UTF8)
            if ($txt -and $txt.Trim()) {
                $script:LyricsOnlineMem[$key] = $txt
                return @{ Ok = $true; Raw = $txt; Retry = $false }
            }
        }
    } catch { }
    $cool = $script:LyricsOnlineCooldownUntil
    if ($cool -and (Get-Date) -lt [DateTime]$cool) { return @{ Ok = $false; Raw = ''; Retry = $true } }
    $url = $base.TrimEnd('/') + '/search?track_name=' + [uri]::EscapeDataString($t) + '&artist_name=' + [uri]::EscapeDataString($a)
    $raw = ''
    $netErr = $false
    try { $raw = Get-CoverHttpText -Url $url -TimeoutMs 4500 }
    catch {
        $status = 0
        try { if ($_.Exception.Response) { $status = [int]$_.Exception.Response.StatusCode } } catch { }
        if ($status -eq 404) { $raw = '[]' } else { $netErr = $true }
    }
    if ($netErr) {
        $script:LyricsOnlineCooldownUntil = (Get-Date).AddSeconds(180)
        return @{ Ok = $false; Raw = ''; Retry = $true }
    }
    $text = ''
    $parsed = $false
    try {
        $obj = $raw | ConvertFrom-Json
        $arr = @()
        if ($obj -is [System.Array]) { $arr = $obj }
        elseif ($null -ne $obj) { $arr = @($obj) }
        $parsed = $true
        $best = $null
        $bestScore = -1000
        $aNorm = $a.ToLowerInvariant()
        $tNorm = $t.ToLowerInvariant()
        foreach ($it in $arr) {
            if ($null -eq $it) { continue }
            $sy = ''; $pl = ''
            if ($null -ne $it.PSObject.Properties['syncedLyrics']) { $sy = [string]$it.syncedLyrics }
            if ($null -ne $it.PSObject.Properties['plainLyrics']) { $pl = [string]$it.plainLyrics }
            if (-not ($sy -and $sy.Trim()) -and -not ($pl -and $pl.Trim())) { continue }
            $score = 0
            if ($sy -and $sy.Trim()) { $score += 20 }
            $ia = ''; $ti = ''
            if ($null -ne $it.PSObject.Properties['artistName']) { $ia = ([string]$it.artistName).ToLowerInvariant() }
            if ($null -ne $it.PSObject.Properties['trackName']) { $ti = ([string]$it.trackName).ToLowerInvariant() }
            if ($ia -and $aNorm) {
                if ($ia -eq $aNorm) { $score += 12 }
                elseif ($ia.Contains($aNorm) -or $aNorm.Contains($ia)) { $score += 6 }
            }
            if ($ti -and $tNorm) {
                if ($ti -eq $tNorm) { $score += 12 }
                elseif ($ti.Contains($tNorm) -or $tNorm.Contains($ti)) { $score += 6 }
            }
            if ($Duration -gt 0 -and $null -ne $it.PSObject.Properties['duration'] -and $it.duration) {
                $dd = [Math]::Abs([double]$it.duration - $Duration)
                if ($dd -le 2.5) { $score += 8 } elseif ($dd -le 8.0) { $score += 3 }
            }
            if ($score -gt $bestScore) { $bestScore = $score; $best = $it }
        }
        if ($null -ne $best) {
            $sy = ''; $pl = ''
            if ($null -ne $best.PSObject.Properties['syncedLyrics']) { $sy = [string]$best.syncedLyrics }
            if ($null -ne $best.PSObject.Properties['plainLyrics']) { $pl = [string]$best.plainLyrics }
            if ($sy -and $sy.Trim()) { $text = $sy.Trim() }
            elseif ($pl -and $pl.Trim()) { $text = $pl.Trim() }
        }
    } catch { $parsed = $false }
    if (-not $parsed) {
        $script:LyricsOnlineCooldownUntil = (Get-Date).AddSeconds(180)
        return @{ Ok = $false; Raw = ''; Retry = $true }
    }
    if ($text) {
        $script:LyricsOnlineMem[$key] = $text
        try {
            if (-not (Test-Path -LiteralPath $script:LyricsOnlineCacheDir)) { New-Item -ItemType Directory -Force -Path $script:LyricsOnlineCacheDir | Out-Null }
            [IO.File]::WriteAllText($disk, $text, (New-Object System.Text.UTF8Encoding($false)))
        } catch { }
        return @{ Ok = $true; Raw = $text; Retry = $false }
    }
    $script:LyricsOnlineMem[$key] = $false
    return $none
}

function Get-CurrentLyrics {
    # Текст песни для текущего трека: вложенный в теги или рядом (.lrc/.txt), иначе - из интернета (LRCLIB).
    if (-not $script:LyricsCache) { $script:LyricsCache = @{} }
    $key = ''
    $path = ''
    if ($script:CurrentSource -eq 'yandex') {
        $t = Get-YandexActiveTrack
        if ($t) { $key = 'yandex:' + [string]$t.Id }
    } elseif ($script:CurrentSource -eq 'vk') {
        $t = Get-VkActiveTrack
        if ($t) { $key = 'vk:' + [string]$t.OwnerId + '_' + [string]$t.Id }
    } elseif ($script:CurrentSource -eq 'music') {
        $idx = [int]$script:CurrentIndex
        if ($idx -ge 0 -and $idx -lt $script:Music.Count) {
            $path = [string]$script:Music[$idx].Path
            $key = 'file:' + $path
        }
    } elseif ($script:CurrentSource -eq 'radio') {
        if ($script:IcyTitle) { $key = 'radio:' + [string]$script:IcyTitle } else { $key = 'radio' }
    } elseif ($script:Tab -eq 'music' -and $script:CursorIndex -ge 0 -and $script:CursorIndex -lt $script:Music.Count) {
        $path = [string]$script:Music[$script:CursorIndex].Path
        $key = 'file:' + $path
    }
    if (-not $key) { return @{ Lines = @(); Times = @(); Timed = $false; Source = '' } }
    if ($script:LyricsCache.ContainsKey($key)) { return $script:LyricsCache[$key] }
    $ly = $null
    if ($path) { $ly = Get-LyricsForFile -Path $path }
    else { $ly = @{ Lines = @(); Times = @(); Timed = $false; Source = '' } }
    if (-not $ly.Lines -or $ly.Lines.Count -eq 0) {
        $meta = Get-LyricsMeta
        if ($meta.Artist -and $meta.Title) {
            $on = Get-OnlineLyrics -Artist $meta.Artist -Title $meta.Title -Duration ([double]$meta.Duration)
            if ($on.Ok -and $on.Raw) {
                $ly = ConvertFrom-LyricsText -Raw $on.Raw -Source 'online'
            } elseif ($on.Retry) {
                # сеть недоступна / пауза поиска: не запоминаем "пусто", попробуем позже
                return @{ Lines = @(); Times = @(); Timed = $false; Source = '' }
            }
        }
    }
    if ($script:LyricsCache.Count -gt 24) { $script:LyricsCache = @{} }
    $script:LyricsCache[$key] = $ly
    return $ly
}

function Get-LyricLinesCentered {
    # Переносит длинные строки текста по словам. Возвращает массив @{ Text; Src }.
    param($Lyrics, [int]$MaxWidth)
    $out = New-Object System.Collections.Generic.List[object]
    $mw = [Math]::Max(8, $MaxWidth)
    if (-not $Lyrics -or -not $Lyrics.Lines) { return ,$out.ToArray() }
    for ($i = 0; $i -lt $Lyrics.Lines.Count; $i++) {
        $s = ([string]$Lyrics.Lines[$i]).Trim()
        if (-not $s) { continue }
        if ($s.Length -le $mw) { $out.Add(@{ Text = $s; Src = $i }); continue }
        $words = $s -split '\s+'
        $cur = ''
        foreach ($wd in $words) {
            if (-not $cur) { $cur = $wd }
            elseif (($cur.Length + 1 + $wd.Length) -le $mw) { $cur += ' ' + $wd }
            else {
                $out.Add(@{ Text = $cur; Src = $i })
                $cur = $wd
            }
        }
        if ($cur) { $out.Add(@{ Text = $cur; Src = $i }) }
    }
    return ,$out.ToArray()
}

function Get-CurrentLyricIndex {
    param($Lyrics, [double]$Pos)
    if (-not $Lyrics -or -not $Lyrics.Lines -or $Lyrics.Lines.Count -eq 0) { return -1 }
    if ($Lyrics.Timed) {
        $idx = -1
        for ($i = 0; $i -lt $Lyrics.Times.Count; $i++) {
            if ([double]$Lyrics.Times[$i] -le ($Pos + 0.15)) { $idx = $i } else { break }
        }
        return $idx
    }
    $act = ($script:State -eq 'playing' -or $script:State -eq 'paused' -or $script:State -eq 'buffering' -or $script:State -eq 'starting' -or $script:State -eq 'reconnecting')
    if ($act) {
        $dur = [double]$script:TrackDuration
        if ($dur -gt 0 -and $Pos -gt 0) {
            $k = [int][Math]::Floor(($Pos / $dur) * $Lyrics.Lines.Count)
            if ($k -ge $Lyrics.Lines.Count) { $k = $Lyrics.Lines.Count - 1 }
            if ($k -lt 0) { $k = 0 }
            return $k
        }
    }
    return -1
}

function Get-LyricsLayout {
    # Раскладка экрана текста: обложка сверху по центру (квадратный блок 2*ch на ch), текст под ней, волна внизу.
    param([int]$W, [int]$H)
    $ch = [int][Math]::Floor($W / 2)
    if ($ch -gt 34) { $ch = 34 }
    if ($ch -gt ($H - 16)) { $ch = $H - 16 }
    if ($ch -lt 6) { $ch = 6 }
    if ($ch -gt [int][Math]::Floor($W / 2)) { $ch = [int][Math]::Floor($W / 2) }
    if ($ch -lt 2) { $ch = 2 }
    $cw = 2 * $ch
    return @{ Ch = $ch; Cw = $cw; CoverTop = 2; LyrTop = (2 + $ch + 1); LyrBottom = ($H - 7); WaveTop = ($H - 5); WaveBottom = ($H - 3) }
}

function Get-LyricsTrackTitle {
    $di = Get-DisplayItem
    $name = ''
    if ($di) { $name = [string]$di.Name }
    if (-not $name) { $name = '-' }
    $tm = ''
    if ($script:State -eq 'playing' -or $script:State -eq 'paused' -or $script:State -eq 'buffering' -or $script:State -eq 'starting' -or $script:State -eq 'reconnecting') {
        $pos = 0.0; $dur = 0.0
        try { $pos = [double]$script:Wmp.controls.currentPosition } catch { }
        if ($script:CurrentSource -eq 'music' -or $script:CurrentSource -eq 'vk' -or $script:CurrentSource -eq 'yandex') {
            $dur = [double]$script:TrackDuration
            if ($dur -le 0) { try { $dur = [double]$script:Wmp.currentMedia.duration } catch { $dur = 0.0 } }
        }
        if ($dur -gt 0) { $tm = '  ' + (Format-Time $pos) + ' / ' + (Format-Time $dur) }
        elseif ($script:CurrentSource -eq 'radio') { $tm = '  эфир ' + (Format-Time $pos) }
    }
    return (' · ' + $name + ' ·' + $tm)
}

function Update-LyricsRows {
    # Обновляет только изменившиеся строки текста (без предварительной очистки - чтобы текст не моргал).
    param([hashtable]$Desired)
    if (-not $script:LyricsRowsDrawn) { $script:LyricsRowsDrawn = @{} }
    $stale = @($script:LyricsRowsDrawn.Keys)
    foreach ($rk in $stale) {
        if (-not $Desired.ContainsKey($rk)) {
            Write-Cell ([int]$rk) '' 'Gray'
            $script:LyricsRowsDrawn.Remove($rk)
        }
    }
    foreach ($rk in @($Desired.Keys)) {
        $want = [string]$Desired[$rk].Color + '|' + [string]$Desired[$rk].Text
        $have = ''
        if ($script:LyricsRowsDrawn.ContainsKey($rk)) { $have = [string]$script:LyricsRowsDrawn[$rk] }
        if ($have -ne $want) {
            Write-Cell ([int]$rk) ([string]$Desired[$rk].Text) ([string]$Desired[$rk].Color)
            $script:LyricsRowsDrawn[$rk] = $want
        }
    }
}

function Draw-LyricsTitleRow {
    # Верхняя строка режима текста: название трека и время (обновляется отдельно, без перерисовки текста).
    param([int]$W)
    $title = Get-LyricsTrackTitle
    if ($title.Length -gt ($W - 2)) { $title = $title.Substring(0, [Math]::Max(0, $W - 5)) + '...' }
    $tpad = [int][Math]::Floor(($W - $title.Length) / 2)
    if ($tpad -lt 0) { $tpad = 0 }
    Write-Cell 0 ((' ' * $tpad) + $title) 'DarkGray'
}

function Draw-LyricsTextBlock {
    # Рисует текст песни по центру области: текущая строка яркая, соседние приглушены.
    param([int]$W, [int]$Top, [int]$Bottom, $Lyrics, [int]$CurIdx)
    $areaH = $Bottom - $Top + 1
    if ($areaH -lt 1) { return }
    $maxW = $W - 6
    if ($maxW -lt 10) { $maxW = [Math]::Max(4, $W - 2) }
    $entries = Get-LyricLinesCentered -Lyrics $Lyrics -MaxWidth $maxW
    $total = $entries.Count
    if ($total -le 0) { Update-LyricsRows -Desired @{}; return }
    $desired = @{}
    $topPad = 0
    if ($total -le $areaH) {
        $first = 0
        $topPad = [int][Math]::Floor(($areaH - $total) / 2)
    } else {
        $centerEntry = -1
        if ($CurIdx -ge 0) {
            for ($i = 0; $i -lt $total; $i++) { if ([int]$entries[$i].Src -eq $CurIdx) { $centerEntry = $i; break } }
        }
        if ($centerEntry -lt 0) { $first = 0 }
        else { $first = $centerEntry - [int][Math]::Floor($areaH / 2) }
        if ($first -lt 0) { $first = 0 }
        if (($first + $areaH) -gt $total) { $first = $total - $areaH }
        if ($first -lt 0) { $first = 0 }
    }
    $shown = 0
    for ($i = $first; $i -lt $total -and $shown -lt $areaH; $i++) {
        $row = $Top + $topPad + $shown
        $txt = [string]$entries[$i].Text
        $src = [int]$entries[$i].Src
        $color = 'Gray'
        if ($CurIdx -ge 0) {
            if ($src -eq $CurIdx) { $color = 'White' }
            elseif ([Math]::Abs($src - $CurIdx) -eq 1) { $color = 'Gray' }
            else { $color = 'DarkGray' }
        }
        if ($txt.Length -gt $W) { $txt = $txt.Substring(0, [Math]::Max(0, $W - 3)) + '...' }
        $pad = [int][Math]::Floor(($W - $txt.Length) / 2)
        if ($pad -lt 0) { $pad = 0 }
        $desired[[int]$row] = @{ Text = ((' ' * $pad) + $txt); Color = $color }
        $shown++
    }
    Update-LyricsRows -Desired $desired
}

function Get-LyricsWaveRows {
    # Три строки ANSI-строк с полосой-эквалайзером (6 полуячеек высоты: каждая строка - верхняя и нижняя половина).
    # Используются только символы █ и ▄ (есть в любом консольном шрифте, в отличие от ▁▂▃▅▆▇ - они превращались в "?").
    param([int]$W, [int]$H, [double]$Pos, [bool]$Active)
    $esc = [string][char]27
    $full = [string][char]0x2588
    $lower = [string][char]0x2584
    $barW = 2; $gap = 1; $period = 3
    $nb = [int][Math]::Floor(($W + $gap) / $period)
    if ($nb -lt 4) { $nb = 4 }
    if ($nb -gt 48) { $nb = 48 }
    $barsW = $nb * $period - $gap
    $startX = [int][Math]::Floor(($W - $barsW) / 2)
    if ($startX -lt 0) { $startX = 0 }
    $vol = 70.0
    if ($null -ne $script:Volume) { $vol = [double]$script:Volume }
    $scale = 0.45 + 0.55 * ([Math]::Max(0.0, [Math]::Min(1.0, $vol / 100.0)))
    if (-not $Active) { $scale = 0.10 }
    $t = $Pos
    $sbTop = New-Object System.Text.StringBuilder
    $sbMid = New-Object System.Text.StringBuilder
    $sbBot = New-Object System.Text.StringBuilder
    [void]$sbTop.Append(' ' * $startX)
    [void]$sbMid.Append(' ' * $startX)
    [void]$sbBot.Append(' ' * $startX)
    for ($i = 0; $i -lt $nb; $i++) {
        $u = ($i - ($nb - 1) / 2.0) / [Math]::Max(1.0, $nb * 0.32)
        $env = [Math]::Exp(-$u * $u)
        $w1 = 0.5 + 0.5 * [Math]::Sin($t * 2.4 + $i * 0.52)
        $w2 = 0.5 + 0.5 * [Math]::Sin($t * 4.1 - $i * 1.05 + 0.8)
        $beat = [Math]::Pow(0.5 + 0.5 * [Math]::Sin($t * 6.2831853 * 2.1), 5.0)
        $lv = $env * (0.34 + 0.44 * $w1 + 0.30 * $w2) * (0.56 + 0.62 * $beat)
        # небольшой запас по высоте, чтобы волна занимала все три строки (6 полуячеек) и при средней громкости
        $lv = $lv * $scale * 1.4
        if ($lv -lt 0) { $lv = 0 }
        if ($lv -gt 1) { $lv = 1 }
        # высота столбика в полуячейках (0..6): нижняя строка - уровни 1-2, средняя - 3-4, верхняя - 5-6
        $hh = [int][Math]::Round($lv * 6.0)
        if ($hh -lt 0) { $hh = 0 }
        if ($hh -gt 6) { $hh = 6 }
        if ($Active -and $hh -lt 1) { $hh = 1 }
        $p = $i / [Math]::Max(1, $nb - 1)
        if ($p -lt 0.5) {
            $k = $p * 2.0
            $cr = 150 + (90 - 150) * $k; $cg = 146 + (210 - 146) * $k; $cb = 220 + (236 - 220) * $k
        } else {
            $k = ($p - 0.5) * 2.0
            $cr = 90 + (240 - 90) * $k; $cg = 210 + (150 - 210) * $k; $cb = 236 + (110 - 236) * $k
        }
        $bright = 0.60 + 0.40 * ($hh / 6.0)
        $cr = [int][Math]::Round($cr * $bright); $cg = [int][Math]::Round($cg * $bright); $cb = [int][Math]::Round($cb * $bright)
        $cTop = ' '; $cMid = ' '; $cBot = ' '
        if ($hh -ge 2) { $cBot = $full } elseif ($hh -ge 1) { $cBot = $lower }
        if ($hh -ge 4) { $cMid = $full } elseif ($hh -ge 3) { $cMid = $lower }
        if ($hh -ge 6) { $cTop = $full } elseif ($hh -ge 5) { $cTop = $lower }
        $colcode = $esc + '[38;2;' + $cr + ';' + $cg + ';' + $cb + 'm'
        [void]$sbTop.Append($colcode + ($cTop * $barW) + ' ')
        [void]$sbMid.Append($colcode + ($cMid * $barW) + ' ')
        [void]$sbBot.Append($colcode + ($cBot * $barW) + ' ')
    }
    $used = $startX + $nb * $period
    $tail = $W - $used
    if ($tail -lt 0) { $tail = 0 }
    [void]$sbTop.Append($esc + '[0m' + (' ' * $tail))
    [void]$sbMid.Append($esc + '[0m' + (' ' * $tail))
    [void]$sbBot.Append($esc + '[0m' + (' ' * $tail))
    return @($sbTop.ToString(), $sbMid.ToString(), $sbBot.ToString())
}

function Draw-LyricsWave {
    param([int]$W, [int]$H, [double]$Pos, [bool]$Active)
    $top = $H - 5
    $bot = $H - 3
    if ($top -lt 0 -or $bot -ge $H) { return }
    if ($script:VtImages) {
        $rows = Get-LyricsWaveRows -W $W -H $H -Pos $Pos -Active $Active
        for ($k = 0; $k -lt 3; $k++) {
            try { [Console]::SetCursorPosition(0, $top + $k); [Console]::Write([string]$rows[$k]) } catch { }
        }
        try { [Console]::ResetColor() } catch { }
    } else {
        $nb = 14; $bars = ''
        $t = $Pos
        for ($i = 0; $i -lt $nb; $i++) {
            $u = ($i - ($nb - 1) / 2.0) / ($nb * 0.30)
            $env = [Math]::Exp(-$u * $u)
            $w1 = 0.5 + 0.5 * [Math]::Sin($t * 2.4 + $i * 0.7)
            $lv = $env * (0.25 + 0.6 * $w1)
            if (-not $Active) { $lv *= 0.15 }
            $cnt = [int][Math]::Round($lv * 6)
            if ($cnt -lt 1 -and $Active) { $cnt = 1 }
            $bars += ('#' * $cnt).PadLeft(2) + ' '
        }
        $pad = [int][Math]::Floor(($W - $bars.Length) / 2)
        if ($pad -lt 0) { $pad = 0 }
        Write-Cell $bot ((' ' * $pad) + $bars) 'DarkCyan'
    }
}

function Draw-LyricsFooter {
    param([int]$W, [int]$H)
    $now = Get-Date
    if ($script:Message -and $now -lt $script:MessageUntil) {
        $txt = ' ' + [string]$script:Message
        $col = 'Yellow'
        if ($script:MessageIsError) { $col = 'Red' }
    } else {
        $txt = ' L: выйти | Пробел-пауза | <-/->: трек | +/-: громкость | T: в трей | Q-выход'
        $col = 'DarkGray'
    }
    if ($txt.Length -gt $W) { $txt = $txt.Substring(0, $W) }
    Write-Cell ($H - 1) $txt $col
}

function Draw-LyricsScreen {
    # Полный экран режима текста: 3D-обложка (если есть), текст песни, волна-эквалайзер.
    $winW = 0; $winH = 0
    try { $winW = [Console]::WindowWidth; $winH = [Console]::WindowHeight } catch { return }
    if ($winW -lt 1 -or $winH -lt 1) { return }
    $w = [Math]::Max(20, $winW - 1)
    $h = [Math]::Max(1, $winH)
    $needClear = [bool]$script:LyricsNeedClear
    if ($winW -ne $script:LastWinW -or $winH -ne $script:LastWinH) {
        $script:LastWinW = $winW; $script:LastWinH = $winH
        $needClear = $true
    }
    $script:DrawX = 0; $script:DrawW = $w; $script:DrawH = $h
    if ($needClear) {
        for ($r = 0; $r -lt $h; $r++) {
            try { [Console]::SetCursorPosition(0, $r); [Console]::Write((' ' * $w)) } catch { }
        }
        $script:CoverSixelRect = ''
        $script:CoverSixelRectInfo = $null
        $script:LyricsRowsDrawn = @{}
        $script:LyricsNeedClear = $false
    }
    $ly = Get-CurrentLyrics
    $active = ($script:State -eq 'playing' -or $script:State -eq 'paused' -or $script:State -eq 'buffering' -or $script:State -eq 'starting' -or $script:State -eq 'reconnecting')
    $pos = 0.0
    if ($active) { try { $pos = [double]$script:Wmp.controls.currentPosition } catch { $pos = 0.0 } }
    $curIdx = Get-CurrentLyricIndex -Lyrics $ly -Pos $pos
    $lay = Get-LyricsLayout -W $w -H $h
    $coverRows = $null
    $hdFrame = $null
    if ($script:VtImages) {
        try { $hdFrame = Get-CoverHdFrame -W $lay.Cw -H $lay.Ch -ForceStyle '3d' } catch { $hdFrame = $null }
        if ($null -eq $hdFrame) {
            try { $coverRows = Get-CoverDisplayRows -W $lay.Cw -H $lay.Ch -ForceStyle '3d' } catch { $coverRows = $null }
        }
    }
    $hasCover = ($null -ne $hdFrame -or $null -ne $coverRows)
    # Заголовок
    Draw-LyricsTitleRow -W $w
    Write-Cell 1 '' 'Gray'
    if ($hasCover) {
        $cxp = [int][Math]::Floor(($w - $lay.Cw) / 2)
        if ($hdFrame) {
            Show-CoverHdFrame -Top $lay.CoverTop -Col $cxp -ClearX 0 -ClearW $w -H $lay.Ch -Dcs $hdFrame
        } else {
            $script:CoverSixelRect = ''
            $script:CoverSixelRectInfo = $null
            $padL = ' ' * $cxp
            $padR = ' ' * ($w - $cxp - $lay.Cw)
            for ($i = 0; $i -lt $lay.Ch; $i++) {
                if ($i -ge $coverRows.Count) { break }
                try {
                    [Console]::SetCursorPosition(0, $lay.CoverTop + $i)
                    [Console]::Write($padL + $coverRows[$i] + $padR)
                } catch { }
            }
            try { [Console]::ResetColor() } catch { }
        }
        Write-Cell ($lay.CoverTop + $lay.Ch) '' 'Gray'
        $lyrTop = $lay.LyrTop
    } else {
        $script:CoverSixelRect = ''
        $script:CoverSixelRectInfo = $null
        # Нет обложки: очищаем область обложки и показываем только текст.
        for ($r = 2; $r -lt $lay.LyrTop; $r++) { Write-Cell $r '' 'Gray' }
        $lyrTop = 3
    }
    $lyrBottom = $h - 7
    if ($lyrBottom -lt $lyrTop) { $lyrBottom = $lyrTop }
    $hasLyrics = ($ly.Lines -and $ly.Lines.Count -gt 0)
    if ($hasLyrics) {
        Draw-LyricsTextBlock -W $w -Top $lyrTop -Bottom $lyrBottom -Lyrics $ly -CurIdx $curIdx
    } else {
        $notice = 'Обложка и текст песни не найдены.'
        if ($hasCover) { $notice = 'Текст песни не найден.' }
        $nr = [int][Math]::Floor(($lyrTop + $lyrBottom) / 2)
        $npad = [int][Math]::Floor(($w - $notice.Length) / 2)
        if ($npad -lt 0) { $npad = 0 }
        Update-LyricsRows -Desired @{ [int]$nr = @{ Text = ((' ' * $npad) + $notice); Color = 'DarkGray' } }
    }
    Draw-LyricsWave -W $w -H $h -Pos $pos -Active $active
    Draw-LyricsFooter -W $w -H $h
    $script:LyricsLastCoverTick = -1
}

function Get-LyricsAnimSignature {
    # Кадр анимации режима текста: волна 10 кадров/с + поворот 3D-обложки 6 кадров/с.
    if (-not $script:VtImages) { return '' }
    if ($script:State -ne 'playing' -and $script:State -ne 'paused') { return '' }
    try {
        $winW = [Console]::WindowWidth; $winH = [Console]::WindowHeight
        $pos = [double]$script:Wmp.controls.currentPosition
        $coverTick = [int][Math]::Floor($pos * 6.0) % 48
        if ($coverTick -lt 0) { $coverTick = 0 }
        $waveTick = [int][Math]::Floor($pos * 10.0)
        return ('lyr|' + $winW + 'x' + $winH + '|' + $waveTick + '|' + $coverTick + '|' + $script:State)
    } catch { return '' }
}

function Draw-LyricsAnim {
    # Быстрая перерисовка: волна каждый кадр, 3D-обложка - при смене кадра поворота.
    try {
        $winW = [Console]::WindowWidth; $winH = [Console]::WindowHeight
        $w = [Math]::Max(20, $winW - 1)
        $h = [Math]::Max(1, $winH)
        if (-not $script:VtImages) { return }
        $active = ($script:State -eq 'playing' -or $script:State -eq 'paused')
        $pos = 0.0
        if ($active) { try { $pos = [double]$script:Wmp.controls.currentPosition } catch { $pos = 0.0 } }
        $lay = Get-LyricsLayout -W $w -H $h
        $tickC = [int][Math]::Floor($pos * 6.0) % 48
        if ($tickC -lt 0) { $tickC = 0 }
        if ($tickC -ne $script:LyricsLastCoverTick) {
            $rows = $null
            $hdFrame = $null
            try { $hdFrame = Get-CoverHdFrame -W $lay.Cw -H $lay.Ch -ForceStyle '3d' } catch { $hdFrame = $null }
            if (-not $hdFrame) {
                try { $rows = Get-CoverDisplayRows -W $lay.Cw -H $lay.Ch -ForceStyle '3d' } catch { $rows = $null }
            }
            $cxp = [int][Math]::Floor(($w - $lay.Cw) / 2)
            if ($hdFrame) {
                Show-CoverHdFrame -Top $lay.CoverTop -Col $cxp -ClearX 0 -ClearW $w -H $lay.Ch -Dcs $hdFrame
            } elseif ($rows) {
                $script:CoverSixelRect = ''
                $script:CoverSixelRectInfo = $null
                $padL = ' ' * $cxp
                $padR = ' ' * ($w - $cxp - $lay.Cw)
                for ($i = 0; $i -lt $lay.Ch; $i++) {
                    if ($i -ge $rows.Count) { break }
                    try { [Console]::SetCursorPosition(0, $lay.CoverTop + $i); [Console]::Write($padL + $rows[$i] + $padR) } catch { }
                }
                try { [Console]::ResetColor() } catch { }
            } else {
                $script:CoverSixelRect = ''
                $script:CoverSixelRectInfo = $null
            }
            $script:LyricsLastCoverTick = $tickC
        }
        Draw-LyricsWave -W $w -H $h -Pos $pos -Active $active
    } catch { }
}

function Get-LyricsViewSignature {
    # Подпись статического содержимого экрана текста (без времени/позиции - они обновляются отдельно, чтобы текст не моргал).
    $now = Get-Date
    $di = Get-DisplayItem
    $name = ''
    if ($di) { $name = [string]$di.Name }
    $active = ($script:State -eq 'playing' -or $script:State -eq 'paused' -or $script:State -eq 'buffering' -or $script:State -eq 'starting' -or $script:State -eq 'reconnecting')
    $pos = 0.0
    if ($active) { try { $pos = [double]$script:Wmp.controls.currentPosition } catch { $pos = 0.0 } }
    $ly = Get-CurrentLyrics
    $cur = Get-CurrentLyricIndex -Lyrics $ly -Pos $pos
    $lyCount = 0
    if ($ly -and $ly.Lines) { $lyCount = $ly.Lines.Count }
    $msg = ''
    if ($script:Message -and $now -lt $script:MessageUntil) { $msg = [string]$script:Message + '|' + [string]$script:MessageIsError }
    $parts = @($script:State, $script:CurrentSource, $script:CurrentIndex, $name, $lyCount, $cur, $msg, $ly.Source)
    try { $parts += [int]([Console]::WindowWidth - 1); $parts += [int][Console]::WindowHeight } catch { }
    return ($parts -join '|')
}

function Get-LyricsTitleSignature {
    # Подпись верхней строки (название + время) - меняется раз в секунду, перерисовывается только она.
    $di = Get-DisplayItem
    $name = ''
    if ($di) { $name = [string]$di.Name }
    $pos = -1.0; $dur = 0.0
    $act = ($script:State -eq 'playing' -or $script:State -eq 'paused' -or $script:State -eq 'buffering' -or $script:State -eq 'starting' -or $script:State -eq 'reconnecting')
    if ($act) {
        try { $pos = [double]$script:Wmp.controls.currentPosition } catch { $pos = 0.0 }
        if ($script:CurrentSource -eq 'music' -or $script:CurrentSource -eq 'vk' -or $script:CurrentSource -eq 'yandex') {
            $dur = [double]$script:TrackDuration
            if ($dur -le 0) { try { $dur = [double]$script:Wmp.currentMedia.duration } catch { $dur = 0.0 } }
        }
    }
    return ([string]$script:State + '|' + [string]$script:CurrentSource + '|' + [string]$script:CurrentIndex + '|' + $name + '|' + [int]$pos + '|' + [int]$dur)
}

function Get-SplitLayout {
    # Раскладка с левой панелью обложки: 55% ширины (до 96 колонок), справа - не меньше 50.
    param([int]$W, [int]$H)
    if (-not ($W -ge 84 -and $H -ge 20)) { return @{ Split = $false; LW = 0; LP = 0; RW = 0 } }
    $lw = [int][Math]::Floor($W * 0.55)
    if ($lw -gt 96) { $lw = 96 }
    if (($W - $lw) -lt 50) { $lw = $W - 50 }
    if ($lw -lt 28) { $lw = 28 }
    return @{ Split = $true; LW = $lw; LP = $lw - 1; RW = $W - $lw }
}

function Get-CoverFrameSignature {
    # Кадр вращения 3D-обложки: меняется 6 раз в секунду, пока трек играет (или на паузе).
    if (-not $script:VtImages) { return '' }
    $cs = [string]$script:CoverStyle
    if ($cs -eq 'pixel' -or $cs -eq 'cassette') { $cs = 'art' }
    if ($cs -ne '3d') { return '' }
    if ($script:State -ne 'playing' -and $script:State -ne 'paused') { return '' }
    try {
        $winW = [Console]::WindowWidth; $winH = [Console]::WindowHeight
        $w = [Math]::Max(20, $winW - 1); $h = [Math]::Max(1, $winH)
        if ($w -lt 84 -or $h -lt 20) { return '' }
        $pos = [double]$script:Wmp.controls.currentPosition
    } catch { return '' }
    $tick = [int][Math]::Floor($pos * 6.0) % 48
    if ($tick -lt 0) { $tick = 0 }
    return ('3d|' + $winW + 'x' + $winH + '|' + $tick)
}

function Draw-CoverFrame {
    # Быстрая перерисовка только области обложки (для вращения 3D-обложки, без перерисовки всего экрана).
    try {
        $winW = [Console]::WindowWidth; $winH = [Console]::WindowHeight
        $w = [Math]::Max(20, $winW - 1); $h = [Math]::Max(1, $winH)
        $lay = Get-SplitLayout $w $h
        if (-not $lay.Split) { return }
        $lp = $lay.LP
        $ch = [int][Math]::Floor($lp / 2)
        $maxCh = $h - 11
        if ($ch -gt $maxCh) { $ch = $maxCh }
        if ($ch -lt 4) { $ch = 4 }
        $cw = [Math]::Min($lp, 2 * $ch)
        $cxp = [int][Math]::Floor(($lp - $cw) / 2)
        $hdFrame = $null
        try { $hdFrame = Get-CoverHdFrame -W $cw -H $ch } catch { $hdFrame = $null }
        if ($hdFrame) {
            Show-CoverHdFrame -Top 2 -Col $cxp -ClearX 0 -ClearW $lp -H $ch -Dcs $hdFrame
            return
        }
        $script:CoverSixelRect = ''
        $script:CoverSixelRectInfo = $null
        $rows = Get-CoverDisplayRows -W $cw -H $ch
        if ($null -eq $rows) { return }
        $padL = ' ' * $cxp
        $padR = ' ' * ($lp - $cxp - $cw)
        for ($i = 0; $i -lt $ch; $i++) {
            if ($i -ge $rows.Count) { break }
            [Console]::SetCursorPosition(0, 2 + $i)
            [Console]::Write($padL + $rows[$i] + $padR)
        }
        try { [Console]::ResetColor() } catch { }
    } catch { }
}

function Draw-Dashboard {
    $winW = 0; $winH = 0
    try { $winW = [Console]::WindowWidth; $winH = [Console]::WindowHeight } catch { return }
    if ($winW -lt 1 -or $winH -lt 1) { return }
    $w = [Math]::Max(20, $winW - 1)
    $h = [Math]::Max(1, $winH)
    if ($winW -ne $script:LastWinW -or $winH -ne $script:LastWinH) {
        $script:LastWinW = $winW
        $script:LastWinH = $winH
        try { [Console]::Clear() } catch { }
        $script:CoverSixelRect = ''
        $script:CoverSixelRectInfo = $null
    }
    $script:DrawX = 0
    $script:DrawW = $w
    $script:DrawH = $h
    $sep = '─' * $w
    $isMusic = ($script:Tab -eq 'music')
    $isVk = ($script:Tab -eq 'vk')
    $isYandex = ($script:Tab -eq 'yandex')

    $item = Get-DisplayItem
    if ($item.Source -eq 'music') {
        if ($item.Index -ge 0) { $stationLine = " Трек:     $($item.Index + 1). $($item.Name)  [$($item.Tag)]" }
        else { $stationLine = ' Трек:     не выбран' }
    } elseif ($item.Source -eq 'vk') {
        if ($item.Wave) {
            if ($item.Tag) { $stationLine = " VK Волна: $($item.Name)  [$($item.Tag)]" }
            else { $stationLine = " VK Волна: $($item.Name)" }
        } elseif ($item.Index -ge 0) {
            if ($item.Tag) { $stationLine = " VK:       $($item.Index + 1). $($item.Name)  [$($item.Tag)]" }
            else { $stationLine = " VK:       $($item.Index + 1). $($item.Name)" }
        } elseif (-not $script:VkToken) { $stationLine = ' VK:       вход не выполнен' }
        else { $stationLine = ' VK:       не выбран' }
    } elseif ($item.Source -eq 'yandex') {
        if ($item.Wave) {
            if ($item.Tag) { $stationLine = " Яндекс Волна: $($item.Name)  [$($item.Tag)]" }
            else { $stationLine = " Яндекс Волна: $($item.Name)" }
        } elseif ($item.Index -ge 0) {
            if ($item.Tag) { $stationLine = " Яндекс:   $($item.Index + 1). $($item.Name)  [$($item.Tag)]" }
            else { $stationLine = " Яндекс:   $($item.Index + 1). $($item.Name)" }
        } else { $stationLine = ' Яндекс:   не выбран' }
    } else {
        $stationLine = ' Трек:     не выбран'
    }
    $nowLine = ' Сейчас:   ' + (Get-NowText)

    $barW = 20
    $filled = [int][Math]::Round($script:Volume / 100 * $barW)
    $bar = ('#' * $filled).PadRight($barW, '-')
    $volText = " Громкость: [$bar] $($script:Volume)%"
    if ($script:Muted) { $volText += '  (без звука)' }
    if ($script:Muted) { $volColor = 'DarkGray' } else { $volColor = 'Green' }

    $si = Get-StatusInfo

    # Правый блок строки вкладок: режимы повтора/перемешивания и время; берём самый длинный вариант, который помещается.
    $modeBadge = Get-ModeBadgeText
    $isPlayingState = ($script:State -eq 'playing' -or $script:State -eq 'paused')
    $timeText = ''
    if ($isPlayingState) {
        $pos = '00:00'
        $dur = '--:--'
        try { $pos = Format-Time ([double]$script:Wmp.controls.currentPosition) } catch { }
        if ($script:TrackDuration -gt 0) { $dur = Format-Time $script:TrackDuration }
        $timeText = "$pos / $dur"
    }
    $rightCands = @()
    if ($isPlayingState) {
        if ($modeBadge) {
            $rightCands += ($modeBadge + ' | ' + $timeText + ' | Tab ')
            $rightCands += ($modeBadge + ' | ' + $timeText + ' ')
            $rightCands += ($modeBadge + ' | ' + $timeText)
        } else {
            $rightCands += ($timeText + ' | Tab ')
            $rightCands += ($timeText + ' ')
        }
    } else {
        if ($modeBadge) {
            $rightCands += ($modeBadge + ' | Tab: вкладка ')
            $rightCands += ($modeBadge + ' ')
            $rightCands += $modeBadge
        } else {
            $rightCands += 'Tab - сменить вкладку '
        }
    }
    $tabsLen = 47
    $right = ''
    foreach ($cand in $rightCands) {
        if (($tabsLen + $cand.Length + 1) -le $w) { $right = $cand; break }
    }
    if (-not $right) {
        if ($isPlayingState) { $right = $timeText + ' ' }
    }

    $tabSegs = @()
    $tabTitles = @(
        @{ Name = 'music'; Title = ' Плейлист ' },
        @{ Name = 'vk'; Title = ' VK Музыка ' },
        @{ Name = 'yandex'; Title = ' Яндекс Музыка ' }
    )
    for ($ti = 0; $ti -lt $tabTitles.Count; $ti++) {
        $td = $tabTitles[$ti]
        $tfg = 'DarkGray'; $tbg = ''
        if ($script:Tab -eq $td.Name) { $tfg = 'White' }
        if ($ti -eq 0) { $tabSegs += @{ T = ' ['; F = 'DarkGray'; B = '' } }
        else { $tabSegs += @{ T = ']  ['; F = 'DarkGray'; B = '' } }
        $tabSegs += @{ T = $td.Title; F = $tfg; B = $tbg }
    }
    $tabSegs += @{ T = ']'; F = 'DarkGray'; B = '' }

    $help = Get-HelpLines -IsMusic $isMusic -IsVk $isVk -IsYandex $isYandex
    $lay = Get-SplitLayout $w $h
    $split = $lay.Split
    if ($split) {
        # Левая часть: обложка + название + полоса времени; правая: список и статус вкладки.
        $lw = $lay.LW
        $rw = $lay.RW
        $lp = $lay.LP
        $script:DrawX = 0; $script:DrawW = $w
        Write-Segments 0 $tabSegs $right
        Write-Cell 1 $sep 'DarkGray'
        $script:DrawX = $lw; $script:DrawW = $rw
        Draw-ListPanel $stationLine $nowLine $volText $volColor $si $isMusic $isVk $h $isYandex
        $script:DrawX = 0; $script:DrawW = $lp
        Draw-LeftPanel $item $h
        $script:DrawX = $lw - 1; $script:DrawW = 1
        for ($rr = 2; $rr -le $h - 5; $rr++) { Write-Cell $rr '│' 'DarkGray' }
        $script:DrawX = 0; $script:DrawW = $w
        Write-Cell ($h - 4) $sep 'DarkGray'
        Write-HelpRow ($h - 3) $help[0]
        Write-HelpRow ($h - 2) $help[1]
        Write-Cell ($h - 1) $si.Text $si.Color
    } elseif ($h -ge 18 -and $w -ge 60) {
        $script:DrawX = 0; $script:DrawW = $w
        Write-Segments 0 $tabSegs $right
        Write-Cell 1 $sep 'DarkGray'
        Draw-ListPanel $stationLine $nowLine $volText $volColor $si $isMusic $isVk $h $isYandex
        Write-Cell ($h - 4) $sep 'DarkGray'
        Write-HelpRow ($h - 3) $help[0]
        Write-HelpRow ($h - 2) $help[1]
        Write-Cell ($h - 1) $si.Text $si.Color
    } else {
        $rows = [System.Collections.Generic.List[object]]::new()
        $rows.Add(@($stationLine, 'White'))
        $rows.Add(@($nowLine, 'Yellow'))
        $rows.Add(@($volText, $volColor))
        $rows.Add(@($sep, 'DarkGray'))
        if ($isMusic) {
            $hintPair = @(
                ' Enter: играть | <-/->: трек | E: повтор | Z: микс | Tab: вкладка',
                ' Пробел: пауза | S: стоп | M: тихо | R: заново | C: стиль | L: текст | T | Q'
            )
        } elseif ($isVk) {
            $hintPair = @(
                ' W: волна | Enter: играть | F: поиск | B: плейлисты | E: повтор | Z: микс',
                ' K | Tab | Пробел: пауза | S: стоп | M: без звука | F5 | T | Q'
            )
        } elseif ($isYandex) {
            $hintPair = @(
                ' F: поиск | W: волна | B: плейлисты | Enter: играть | E: повтор | Z: микс',
                ' K | Tab | Пробел: пауза | S: стоп | M: без звука | F5 | T | Q'
            )
        } else {
            $hintPair = @(
                ' Enter: играть | <-/->: трек | E: повтор | Z: микс | Tab: вкладка',
                ' Пробел: пауза | S: стоп | M: тихо | R: заново | C: стиль | L: текст | T | Q'
            )
        }
        $script:DrawX = 0; $script:DrawW = $w
        Write-Segments 0 $tabSegs $right
        $row = 1
        while ($row -lt $h - 1 -and ($row - 1) -lt $rows.Count) {
            Write-Cell $row $rows[$row - 1][0] $rows[$row - 1][1]
            $row++
        }
        for ($hi = 0; $hi -lt $hintPair.Count -and $row -lt $h - 1; $hi++) {
            Write-HelpRow $row $hintPair[$hi]
            $row++
        }
        while ($row -lt $h - 1) { Write-Cell $row '' 'Gray'; $row++ }
        if ($h -ge 2) { Write-Cell ($h - 1) $si.Text $si.Color }
    }
    $script:DrawX = 0
    $script:DrawW = $w
}

function Write-PlainStatus {
    $si = Get-StatusInfo
    $item = Get-DisplayItem
    $line = '[{0}] {1}' -f (Get-Date).ToString('HH:mm:ss'), $si.Text.Trim()
    if ($item.Source -eq 'music') {
        if ($item.Index -ge 0) { $line += " | Трек: $($item.Index + 1). $($item.Name)" }
    } elseif ($item.Source -eq 'vk') {
        if ($item.Wave) { $line += " | VK Волна: $($item.Name)" }
        elseif ($item.Index -ge 0) { $line += " | VK: $($item.Index + 1). $($item.Name)" }
    } elseif ($item.Source -eq 'yandex') {
        if ($item.Wave) { $line += " | Яндекс Волна: $($item.Name)" }
        elseif ($item.Index -ge 0) { $line += " | Яндекс: $($item.Index + 1). $($item.Name)" }
    }
    if ($script:State -ne 'idle' -and $script:State -ne 'stopped' -and $script:State -ne 'failed') { $line += " | Сейчас: $(Get-NowText)" }
    $line += " | Громкость: $($script:Volume)%"
    if ($script:Muted) { $line += ' (без звука)' }
    Write-Output $line
}

# ============================== Главная часть ==============================

$script:LoadWarning = ''
$script:FolderWarning = ''
$script:CurrentSource = ''
$script:Tab = ([string]$Tab).ToLowerInvariant()
if ($script:Tab -ne 'music' -and $script:Tab -ne 'vk' -and $script:Tab -ne 'yandex') { $script:Tab = 'music' }
$script:CurrentIndex = -1
$script:RadioCursor = 0
$script:RadioListTop = 0
$script:MusicCursor = 0
$script:MusicListTop = 0
$script:VkCursor = 0
$script:VkListTop = 0
$script:CursorIndex = 0
$script:ListTop = 0
$script:State = 'idle'
$script:StateSince = Get-Date
$script:FailedReason = ''
$script:ReconnectAttempts = 0
$script:MaxReconnect = 5
$script:ReconnectDelaySeconds = 2
$script:ReconnectAt = $null
$script:StallTimeout = 20
$script:ConnectTimeout = 25
$script:LastPos = -1.0
$script:LastPosChange = Get-Date
$script:PlayStartedAt = Get-Date
$script:Message = ''
$script:MessageUntil = [DateTime]::MinValue
$script:MessageIsError = $false
$script:InputBuffer = ''
$script:InputDeadline = Get-Date
$script:InputTimeoutMs = 1500
$script:Icy = $null
$script:IcyTitle = ''
$script:IcyAvailable = $false
$script:Muted = $false
$script:Wmp = $null
$script:NoReconnect = [bool]$NoReconnect
$script:UseUi = $false
$script:Interactive = $false
$script:InputMouseEnabled = $false
$script:DrawW = 79
$script:DrawH = 24
$script:DrawX = 0
$script:VtEnabled = $false
$script:VtImages = $false
$script:CoverArtReady = $false
$script:CoverBytesCache = @{}
$script:CoverRenderCache = @{}
$script:CoverPixelCache = @{}
$script:SixelReady = $false
$script:CellW = 0.0
$script:CellH = 0.0
$script:CoverSixelCache = @{}
$script:CoverSixelPaletteCache = @{}
$script:BgR = 12
$script:BgG = 12
$script:BgB = 12
$script:CoverSixelRect = ''
$script:CoverSixelRectInfo = $null
$script:CoverPlaceholderCache = @{}
$script:CoverTagCache = @{}
$script:CoverOnlineMem = @{}
$script:CoverOnlineCooldownUntil = $null
$script:CoverOnlineCacheDir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioCoverCache'
$script:CoverItunesBase = 'https://itunes.apple.com/search'
$script:CoverDeezerBase = 'https://api.deezer.com/search'
if ($env:RADIO_COVER_ITUNES_BASE) { $script:CoverItunesBase = [string]$env:RADIO_COVER_ITUNES_BASE }
if ($env:RADIO_COVER_DEEZER_BASE) { $script:CoverDeezerBase = [string]$env:RADIO_COVER_DEEZER_BASE }
$script:CoverStyle = '3d'
$script:CoverGlyphMode = 'half'
$script:CoverFontRestore = $null
$script:OrigOutputEncoding = $null
$script:LyricsMode = $false
$script:LyricsCache = @{}
$script:LyricsNeedClear = $true
$script:LyricsLastCoverTick = -1
$script:LyricsRowsDrawn = @{}
$script:BarColor = $null
$script:BarColorUntil = $null
$script:CoverFallbackDir = Join-Path $PSScriptRoot 'Covers'
$script:CoverFallbackFiles = $null
$script:CoverFallbackCache = @{}
$script:LyricsApiBase = 'https://lrclib.net/api'
if ($env:RADIO_LYRICS_API_BASE) { $script:LyricsApiBase = [string]$env:RADIO_LYRICS_API_BASE }
$script:LyricsOnlineMem = @{}
$script:LyricsOnlineCooldownUntil = $null
$script:LyricsOnlineCacheDir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioLyricsCache'
$script:TrayIcon = $null
$script:TrayHidden = $false
$script:TrayHwnd = [IntPtr]::Zero
$script:TrayTipShown = $false
$script:TrayWatchAt = [DateTime]::MinValue
$script:TrayTooltipAt = [DateTime]::MinValue
$script:HotkeysReady = $false
$script:HotkeyDefs = @()
$script:HotkeysRegistered = @()
$script:HotkeysFailed = @()
$script:PlaylistsOpen = $false
$script:PlaylistsTab = ''
$script:PlaylistsCursor = 0
$script:PlaylistsTop = 0
$script:LastWinW = 0
$script:LastWinH = 0
$script:RedrawRequested = $false
$script:QuitRequested = $false
$script:OrigTitle = ''
$script:OrigCtrlC = $false
$script:Music = [System.Collections.Generic.List[object]]::new()
$script:MusicFingerprint = ''
$script:LibraryScanned = $false
$script:TrackDuration = 0.0
$script:MusicTagLabel = ''
$script:MusicTagLoaded = $false

# VK Музыка: состояние, пути к файлам, адрес API.
$vkTokenParam = [string]$VkToken
$script:VkToken = ''
$script:Vk = [System.Collections.Generic.List[object]]::new()
$script:VkLoaded = $false
$script:VkLoading = $false
$script:VkError = ''
$script:VkLoadedAt = $null
$script:VkSaveError = ''
$script:VkApiBase = 'https://api.vk.com/method/'
if ($env:RADIO_VK_API_BASE) { $script:VkApiBase = [string]$env:RADIO_VK_API_BASE }
$script:VkApiVersion = '5.131'
$script:VkTokenFile = Join-Path $PSScriptRoot 'vk-token.txt'
$script:VkReadmeFile = Join-Path $PSScriptRoot 'VK-README.txt'
$script:VkAuthUrl = 'https://oauth.vk.com/authorize?client_id=6767438&scope=audio,offline&redirect_uri=https://oauth.vk.com/blank.html&display=page&response_type=token'
$script:VkAuthUrlAlt = 'https://oauth.vk.com/authorize?client_id=6463690&scope=audio,offline&redirect_uri=https://oauth.vk.com/blank.html&display=page&response_type=token'
$script:VkHlsCacheDir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioVkCache'
$script:VkPreparing = $false
$script:VkPrepPercent = 0
# Плейлисты VK и поиск (фильтр) по своему списку.
$script:VkOwnList = [System.Collections.Generic.List[object]]::new()
$script:VkBaseList = [System.Collections.Generic.List[object]]::new()
$script:VkFilter = ''
$script:VkPlaylistActive = $null
$script:VkPlaylistTracks = $null
$script:VkPlaylistLoading = $false
$script:VkPlaylists = [System.Collections.Generic.List[object]]::new()
$script:VkPlaylistsLoaded = $false
$script:VkPlaylistsLoading = $false
$script:VkPlaylistsError = ''
$script:VkUserId = 0
$script:VkPlayingKey = ''

# Яндекс Музыка: поиск, «Моя волна» (rotor) и воспроизведение через API Яндекс Музыки.
$script:Yandex = [System.Collections.Generic.List[object]]::new()
$script:YandexCursor = 0
$script:YandexListTop = 0
$script:YandexQuery = ''
$script:YandexSearched = $false
$script:YandexSearching = $false
$script:YandexError = ''
$script:YandexPreparing = $false
$script:YandexPrepName = ''
$script:YandexPrepPercent = 0
# Плейлисты Яндекс Музыки: результаты поиска хранятся отдельно от отображаемого списка.
$script:YandexSearchList = [System.Collections.Generic.List[object]]::new()
$script:YandexPlaylistActive = $null
$script:YandexPlaylistTracks = $null
$script:YandexPlaylistLoading = $false
$script:YandexPlaylists = [System.Collections.Generic.List[object]]::new()
$script:YandexPlaylistsLoaded = $false
$script:YandexPlaylistsLoading = $false
$script:YandexPlaylistsError = ''
$script:YandexLikesLoaded = $false
$script:YandexLikedList = $null
$script:YandexUid = ''
$script:YandexPlayingKey = ''
$script:YandexCacheDir = Join-Path ([IO.Path]::GetTempPath()) 'PsRadioYandexCache'
$script:YandexApiBase = 'https://api.music.yandex.net'
if ($env:RADIO_YANDEX_API_BASE) { $script:YandexApiBase = [string]$env:RADIO_YANDEX_API_BASE }
$script:YandexTokenFile = Join-Path $PSScriptRoot 'yandex-token.txt'
$script:YandexReadmeFile = Join-Path $PSScriptRoot 'YANDEX-README.txt'
$script:YandexOAuthBase = 'https://oauth.yandex.ru'
if ($env:RADIO_YANDEX_OAUTH_BASE) { $script:YandexOAuthBase = [string]$env:RADIO_YANDEX_OAUTH_BASE }
$script:YandexOAuthClientId = '23cabbbdc6cd418abb4b39c32c41195d'
$script:YandexTokenAuthUrl = 'https://oauth.yandex.ru/authorize?response_type=token&client_id=c0ebe342af7d48fbbbfd0e84532a2b50'
$script:YandexOAuthClientSecret = '53bc75238f0c4d08a118e51fe9203300'
$script:YandexToken = ''
$script:YandexRefreshToken = ''
$script:YandexTokenExpiresAt = [long]0
$script:YandexTokenFileMtime = [DateTime]::MinValue
$script:YandexSaveError = ''
if ($env:RADIO_YANDEX_TOKEN) { $script:YandexToken = ConvertTo-YandexToken ([string]$env:RADIO_YANDEX_TOKEN) }
else {
    try { Update-YandexTokenFromDisk } catch { }
    if (-not $script:YandexToken) { $script:YandexToken = Get-SavedYandexToken }
}
$script:YandexWaveActive = $false
$script:YandexWaveTrack = $null
$script:YandexWaveQueue = [System.Collections.Generic.List[object]]::new()
$script:YandexWavePos = 0
$script:YandexWaveFailStreak = 0
$script:YandexWaveSkipAt = $null
$script:YandexWaveErr = ''
$script:YandexWaveHold = $false
$script:YandexWaveRetryAt = $null
$script:YandexWaveRetryCount = 0
$script:YandexWaveLastTrackId = ''
$script:YandexWaveBatchId = ''
$script:YandexWaveSeen = @{}
$script:YandexWaveRecent = [System.Collections.Generic.List[string]]::new()
$script:YandexWaveSeenKey = ''
$script:YandexWaveMood = ''
$script:YandexWaveDiversity = ''
# Повтор (E): 'all' - весь список, 'one' - один текущий трек, 'off' - без повтора. Перемешивание (Z): вперемешку.
$script:RepeatMode = 'all'
$script:ShuffleMode = $false
$script:ShuffleBags = @{}
$script:ShuffleHistory = @{}
$script:HelpPastel = $null

# «Моя волна» (VK): рекомендации VK + запасной вариант - перемешивание своих треков.
$script:WaveActive = $false
$script:WaveTrack = $null
$script:WaveSeen = @{}
$script:WaveRecoPending = [System.Collections.Generic.List[object]]::new()
$script:WaveRecoOffset = 0
$script:WaveRecoFailed = $false
$script:WaveRecoErr = ''
$script:WaveSource = 'reco'
$script:WaveBag = [System.Collections.Generic.List[int]]::new()
$script:WaveBagPos = 0
$script:WaveLastPlayedKey = ''
$script:WaveFailStreak = 0
$script:WaveSkipAt = $null

# Токен VK из параметра -VkToken (сохраняется в vk-token.txt) или из файла vk-token.txt.
if ($vkTokenParam.Trim()) {
    if (-not (Set-VkToken $vkTokenParam)) {
        [Console]::Error.WriteLine('Токен VK не распознан: нужен access_token или ссылка, содержащая access_token=...')
        exit 1
    }
} else {
    $t = Get-SavedVkToken
    if ($t) { $script:VkToken = $t }
}

# Папка с музыкой для вкладки "Плейлист".
try {
    if ($MusicFolder -and $MusicFolder.Trim()) {
        $mf = [Environment]::ExpandEnvironmentVariables($MusicFolder.Trim())
        if (-not [IO.Path]::IsPathRooted($mf)) { $mf = Join-Path (Get-Location).Path $mf }
        $mf = [IO.Path]::GetFullPath($mf)
    } else {
        $mf = Join-Path $PSScriptRoot 'Music'
    }
    if ($mf.Length -gt 3) { $mf = $mf.TrimEnd('\', '/') }
    $script:MusicFolder = $mf
} catch {
    $script:MusicFolder = Join-Path $PSScriptRoot 'Music'
    $script:FolderWarning = 'Некорректный путь к папке музыки.'
}

$script:Stations = Get-AllStations
$script:Music = Get-MusicFiles
$script:MusicFingerprint = Get-MusicFingerprint
$script:LibraryScanned = $true

if ($List) {
    Show-Playlist
    Write-Output ''
    Show-VkStatus
    Show-YandexStatus
    exit 0
}

# Создаём папку для музыки, если её ещё нет.
if (-not $script:FolderWarning -and -not (Test-Path -LiteralPath $script:MusicFolder -PathType Container)) {
    try {
        if (Test-Path -LiteralPath $script:MusicFolder -PathType Leaf) { throw 'путь указывает на файл' }
        [void](New-Item -ItemType Directory -Path $script:MusicFolder -Force -ErrorAction Stop)
        $script:Music = Get-MusicFiles
        $script:MusicFingerprint = Get-MusicFingerprint
    } catch {
        $script:FolderWarning = "Не удалось создать папку для музыки: $($script:MusicFolder)"
    }
}

Initialize-VkReadme
Initialize-YandexReadme
try { Clear-YandexCacheOld } catch { }

$script:StartIndex = -1
$script:StartKind = ''
if ($Track) {
    try {
        $script:StartIndex = Resolve-MusicIndex $Track
    } catch {
        [Console]::Error.WriteLine($_.Exception.Message)
        exit 1
    }
    $script:StartKind = 'music'
    $script:Tab = 'music'
}

try {
    Initialize-Player
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}


# Определяем возможности консоли: интерактивный ввод и полноэкранная панель.
$inputOk = $false
$outputOk = $false
try { $inputOk = -not [Console]::IsInputRedirected } catch { }
try { $outputOk = -not [Console]::IsOutputRedirected } catch { }
if ($inputOk) { $script:Interactive = $true }
if (-not $NoUi -and $inputOk -and $outputOk) { $script:UseUi = $true }

if ($script:Interactive) {
    try { [Console]::TreatControlCAsInput = $true } catch { }
}
if ($script:UseUi) {
    Initialize-ConsoleVt
    try { Initialize-SixelArt } catch { }
    Initialize-CoverArt
    try { Initialize-CoverGlyphMode } catch { }
    try {
        $gmInit = Get-CoverGlyphMode
        if ($gmInit -eq 'braille' -or $gmInit -eq 'quad' -or $script:SixelReady) {
            # UTF-8 на вывод: обложки рисуются символами Брайля (U+2800..U+28FF) или квадрантами, которых нет в CP866.
            $script:OrigOutputEncoding = [Console]::OutputEncoding
            [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
        }
    } catch { $script:OrigOutputEncoding = $null }
    try { Initialize-ConsoleInput } catch { }
    if ('PsRadio.CoverReader' -as [type]) { $script:CoverArtReady = $true }
    try {
        $script:OrigTitle = [Console]::Title
        [Console]::Title = 'Плеер'
        [Console]::CursorVisible = $false
        [Console]::Clear()
    } catch {
        $script:UseUi = $false
    }
    if ($script:UseUi) { try { Initialize-Tray } catch { } }
}

$lastSig = ''
$lastAnim = ''
$lastTitleSig = ''
$loopSw = [Diagnostics.Stopwatch]::StartNew()

try {
    if ($script:StartKind -eq 'music') { Start-MusicPlayback $script:StartIndex }
    if ($script:LoadWarning) { Set-Message $script:LoadWarning -DurationSeconds 8 -IsError }
    elseif ($script:FolderWarning) { Set-Message $script:FolderWarning -DurationSeconds 8 -IsError }

    if ($script:Tab -eq 'vk') { Enter-VkTab }
    elseif ($script:Tab -eq 'yandex') { Enter-YandexTab }
    $nextLibraryCheck = $loopSw.Elapsed.TotalSeconds + 3.0

    while (-not $script:QuitRequested) {
        [System.Windows.Forms.Application]::DoEvents()
        if ($script:HotkeysReady) { Invoke-PendingHotkeys }
        $now = Get-Date

        if ($script:Seconds -gt 0 -and $loopSw.Elapsed.TotalSeconds -ge $script:Seconds) { break }

        if ($script:Interactive) {
            try {
                $guard = 0
                $wheelDelta = 0
                $wheelAlt = $false
                while ($guard -lt 40) {
                    $ev = Get-ConsoleInputEvent
                    if ($null -eq $ev) { break }
                    $guard++
                    if ($ev.Kind -eq 'wheel') {
                        # Несколько событий колеса в одной пачке (терминал может присылать дельту 240 или пару событий на щелчок)
                        # объединяем в один шаг прокрутки/громкости.
                        $wheelDelta += [int]$ev.WheelDelta
                        if ($ev.Alt) { $wheelAlt = $true }
                    } elseif ($ev.Kind -eq 'key') {
                        if ($wheelDelta -ne 0) {
                            Invoke-MouseWheel -Delta $wheelDelta -Alt $wheelAlt
                            $wheelDelta = 0; $wheelAlt = $false
                        }
                        Invoke-Key $ev.Key
                        if ($script:QuitRequested) { break }
                    }
                }
                if ($wheelDelta -ne 0 -and -not $script:QuitRequested) {
                    Invoke-MouseWheel -Delta $wheelDelta -Alt $wheelAlt
                }
            } catch {
                $script:Interactive = $false
            }
        }
        if ($script:QuitRequested) { break }

        if ($script:InputBuffer.Length -gt 0 -and (Get-Date) -ge $script:InputDeadline) { Apply-InputBuffer }

        Update-Player

        if ($loopSw.Elapsed.TotalSeconds -ge $nextLibraryCheck) {
            $nextLibraryCheck = $loopSw.Elapsed.TotalSeconds + 3.0
            try { [void](Update-MusicLibrary) } catch { }
        }

        if ($script:UseUi) {
          try {
            if ($script:TrayHidden) {
                # Окно свёрнуто в трей: звук и логика работают, экран не перерисовываем.
                $script:RedrawRequested = $false
                $lastSig = ''
                $lastAnim = ''
                $lastTitleSig = ''
                if ($script:TrayIcon -and (Get-Date) -ge $script:TrayTooltipAt) {
                    $script:TrayTooltipAt = (Get-Date).AddSeconds(2)
                    try {
                        $tp = 'Плеер: ' + (Get-NowText)
                        if ($tp.Length -gt 63) { $tp = $tp.Substring(0, 60) + '...' }
                        $script:TrayIcon.Text = $tp
                    } catch { }
                }
            } else {
                # Кнопка "свернуть" у окна консоли: уводим окно в трей (значок в области уведомлений).
                if ($script:TrayHwnd -and $script:TrayHwnd -ne [IntPtr]::Zero -and (Get-Date) -ge $script:TrayWatchAt) {
                    $script:TrayWatchAt = (Get-Date).AddMilliseconds(200)
                    try { if ([PsRadio.TrayNative]::IsIconic($script:TrayHwnd)) { Invoke-TrayHide } } catch { }
                }
                if ($script:PlaylistsOpen) {
                    # Отдельное окно плейлистов (VK / Яндекс Музыка) поверх всего экрана.
                    if ($script:RedrawRequested) {
                        $script:RedrawRequested = $false
                        $lastSig = ''
                    }
                    $sig = Get-PlaylistsViewSignature
                    if ($sig -ne $lastSig) {
                        Draw-PlaylistsScreen
                        $lastSig = $sig
                        $lastAnim = ''
                        $lastTitleSig = ''
                    }
                } elseif ($script:LyricsMode) {
                    # Режим текста: 3D-обложка, текст песни и волна-эквалайзер.
                    if ($script:RedrawRequested) {
                        $script:RedrawRequested = $false
                        # Полная очистка перед перерисовкой: после смены трека/выхода из панели не остаётся мусора.
                        $script:LyricsNeedClear = $true
                        $lastSig = ''
                        $lastTitleSig = ''
                    }
                    $sig = Get-LyricsViewSignature
                    if ($sig -ne $lastSig) {
                        Draw-LyricsScreen
                        $lastSig = $sig
                        $lastAnim = Get-LyricsAnimSignature
                        $lastTitleSig = Get-LyricsTitleSignature
                    } else {
                        # Время в заголовке обновляем отдельно - текст песни при этом не перерисовывается и не моргает.
                        $tsig = Get-LyricsTitleSignature
                        if ($tsig -ne $lastTitleSig) {
                            Draw-LyricsTitleRow -W ([Math]::Max(20, [Console]::WindowWidth - 1))
                            $lastTitleSig = $tsig
                        }
                        $anim = Get-LyricsAnimSignature
                        if ($anim -and $anim -ne $lastAnim) {
                            Draw-LyricsAnim
                            $lastAnim = $anim
                        }
                    }
                } else {
                    if ($script:RedrawRequested) {
                        $script:RedrawRequested = $false
                        $lastSig = ''
                    }
                    $sig = Get-ViewSignature
                    if ($sig -ne $lastSig) {
                        Draw-Dashboard
                        $lastSig = $sig
                        $lastAnim = Get-CoverFrameSignature
                    } else {
                        $anim = Get-CoverFrameSignature
                        if ($anim -and $anim -ne $lastAnim) {
                            Draw-CoverFrame
                            $lastAnim = $anim
                        }
                    }
                }
            }
          } catch {
            # Ошибка отрисовки (например, окно консоли изменило размер прямо во время кадра):
            # не роняем плеер, а перерисовываем экран заново на следующей итерации.
            $script:RedrawRequested = $true
            $script:LastWinW = -1
            $script:LastWinH = -1
            $script:LyricsNeedClear = $true
            $lastSig = ''
            $lastAnim = ''
            $lastTitleSig = ''
          }
        } else {
            $sig = Get-PlainSignature
            if ($sig -ne $lastSig) {
                Write-PlainStatus
                $lastSig = $sig
            }
        }
        Start-Sleep -Milliseconds 25
    }
}
finally {
    if ($script:UseUi) { Close-Tray }
    Close-ConsoleInput
    if ($script:CoverFontRestore) {
        try { [void][PsRadio.ConsoleFont]::RestoreState($script:CoverFontRestore) } catch { }
        $script:CoverFontRestore = $null
    }
    if ($script:OrigOutputEncoding) {
        try { [Console]::OutputEncoding = $script:OrigOutputEncoding } catch { }
        $script:OrigOutputEncoding = $null
    }
    try {
        if ($script:Wmp) {
            $script:Wmp.controls.stop()
            $script:Wmp.close()
        }
    } catch { }
    Stop-Icy

    if ($script:UseUi) {
        try { [Console]::ResetColor() } catch { }
        try { [Console]::CursorVisible = $true } catch { }
        if ($script:LyricsMode) { try { [Console]::Clear() } catch { } }
        try { if ($script:OrigTitle) { [Console]::Title = $script:OrigTitle } } catch { }
        try {
            $wh = [Console]::WindowHeight
            [Console]::SetCursorPosition(0, [Math]::Max(0, $wh - 1))
            [Console]::WriteLine()
        } catch { }
    }
    if ($script:Interactive) {
        try { [Console]::TreatControlCAsInput = $false } catch { }
    }
    if ($script:Wmp) {
        try { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($script:Wmp) } catch { }
        $script:Wmp = $null
    }
}
exit 0
