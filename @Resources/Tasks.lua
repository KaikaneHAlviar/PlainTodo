-- Manage the persistent task stack; visible rows are packed from the top.
local tasks = {}
local path, rowHeight, boxSize
local MAX_TASKS = 40

function Initialize()
    path = SKIN:GetVariable('CURRENTPATH') .. '@Resources\\Tasks.txt'
    rowHeight = tonumber(SKIN:GetVariable('RowHeight')) or 27
    boxSize = tonumber(SKIN:GetVariable('BoxSize')) or 13
    local file = io.open(path, 'r')
    if file then
        for line in file:lines() do
            if line ~= '' and #tasks < MAX_TASKS then
                tasks[#tasks + 1] = line
            end
        end
        file:close()
    end
end

function Update()
    return #tasks
end

local function save()
    local file, err = io.open(path, 'w')
    if not file then
        SKIN:Bang('!Log', 'TODO could not save tasks: ' .. tostring(err), 'Error')
        return false
    end
    for _, task in ipairs(tasks) do file:write(task, '\n') end
    file:close()
    return true
end

local entryY = 0
local editing = false
local function option(m, k, v)
    SKIN:Bang('!SetOption', m, k, tostring(v))
end
function Render()
    local showDivider = (SKIN:GetVariable('ShowDivider', 'True') or 'True'):lower() == 'true'
    local y = 0
    if showDivider then
        option('MeterDivider', 'Y', math.floor(rowHeight / 2))
        SKIN:Bang('!ShowMeter', 'MeterDivider')
        y = rowHeight
    else
        SKIN:Bang('!HideMeter', 'MeterDivider')
    end
    for i = 1, MAX_TASKS do
        local check, task, del = 'Check' .. i, 'Task' .. i, 'Delete' .. i
        if tasks[i] then
            option(task, 'Text', tasks[i])
            option(task, 'Y', y)
            SKIN:Bang('!ShowMeter', task)
            SKIN:Bang('!UpdateMeter', task)
            local meter = SKIN:GetMeter(task)
            local h = meter and meter:GetH() or rowHeight
            h = math.max(1, h)
            local offset = math.max(0, math.floor((rowHeight - h) / 2))
            option(task, 'Y', y + offset)
            option(check, 'Y', y + math.floor((rowHeight - boxSize) / 2) - 1)
            option(del, 'Y', y + math.floor(rowHeight / 2))
            SKIN:Bang('!ShowMeter', check)
            SKIN:Bang('!ShowMeter', del)
            y = y + math.max(rowHeight, h - 3)
        else
            SKIN:Bang('!HideMeter', check)
            SKIN:Bang('!HideMeter', task)
            SKIN:Bang('!HideMeter', del)
        end
    end
    entryY = y
    option('MeterEntry', 'Y', y + math.floor(rowHeight / 2))
    option('MeasureInput', 'Y', y)
    if #tasks >= MAX_TASKS then
        SKIN:Bang('!HideMeter', 'MeterEntry')
    else
        SKIN:Bang('!ShowMeter', 'MeterEntry')
    end
    SKIN:Bang('!UpdateMeasure', 'MeasureInput')
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

function OpenEditor()
    if editing or #tasks >= MAX_TASKS then return end
    local result = path .. '.input'
    os.remove(result)
    local x = tonumber(SKIN:GetVariable('CURRENTCONFIGX')) or 0
    local y = (tonumber(SKIN:GetVariable('CURRENTCONFIGY')) or 0) + entryY
    local width = tonumber(SKIN:GetVariable('SkinWidth')) or 370
    local limit = tonumber(SKIN:GetVariable('InputLimit')) or 1000
    local script = SKIN:GetVariable('CURRENTPATH') .. '@Resources\\Editor.ps1'
    local parameter = string.format('-NoProfile -NonInteractive -STA -ExecutionPolicy Bypass -File "%s" -X %d -Y %d -Width %d -RowHeight %d -Limit %d', script, x, y, width, rowHeight, limit)
    editing = true
    option('MeasureEditor', 'Parameter', parameter)
    SKIN:Bang('!UpdateMeasure', 'MeasureEditor')
    SKIN:Bang('!CommandMeasure', 'MeasureEditor', 'Run')
end

function ReadEditor()
    editing = false
    local result = path .. '.input'
    local f = io.open(result, 'rb')
    if not f then return end
    local value = f:read('*a')
    f:close()
    os.remove(result)
    AddValue(value)
end

function AddTask()
    AddValue(SKIN:GetVariable('SubmittedTask', '') or '')
end

function AddValue(value)
    if #tasks >= MAX_TASKS then return end
    value = value:gsub('[\r\n]+', ' '):match('^%s*(.-)%s*$')
    if value == '' then return end
    value = value:gsub('^%l', string.upper)
    tasks[#tasks + 1] = value
    if not save() then table.remove(tasks); return end
    Render()
end

function RemoveTask(index)
    if not tasks[index] then return end
    local removed = table.remove(tasks, index)
    if not save() then table.insert(tasks, index, removed); return end
    Render()
end
