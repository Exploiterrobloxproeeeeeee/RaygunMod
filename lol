local Workspace = game:GetService("Workspace")
local itemsFolder = Workspace:WaitForChild("Items")

-- Configuration
local MODEL_ID = "rbxassetid://108719192754621" 
local MODEL_NAME = "CustomModelAsset"
local TARGET_MODEL_NAME = "Super-Shorty"
local ATTACH_TARGET_NAME = "Body" 
local MODEL_SCALE = 0.6 
local MODEL_OFFSET = CFrame.new(0, 0.07, 0.0046) * CFrame.Angles(0, math.rad(180), math.rad(90))

local function weldModelInternally(model)
    local parts = {}
    for _, v in pairs(model:GetDescendants()) do 
        if v:IsA("BasePart") then table.insert(parts, v) end 
    end
    
    if #parts > 1 then
        local root = model.PrimaryPart or parts[1]
        for _, part in pairs(parts) do
            if part ~= root then
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = root
                weld.Part1 = part
                weld.Parent = root
            end
        end
        return root
    end
    return model:IsA("BasePart") and model or model:FindFirstChildWhichIsA("BasePart", true)
end

local function processPythonModel(mainModel)
    task.wait(0.5)
    local targetPart = mainModel:FindFirstChild(ATTACH_TARGET_NAME, true)
    
    if targetPart and targetPart:IsA("BasePart") then
        
        -- 1. PROCESS CUSTOM MODEL
        local customModel = mainModel:FindFirstChild(MODEL_NAME)
        if not customModel then
            local success, objects = pcall(function() return game:GetObjects(MODEL_ID) end)
            if success and objects and #objects > 0 then
                customModel = objects[1]
                customModel.Name = MODEL_NAME
                
                -- Delete internal Bolt from custom model if it exists
                local bolt = customModel:FindFirstChild("Bolt", true)
                if bolt then bolt:Destroy() end
                
                -- Scaling
                if customModel:IsA("Model") then customModel:ScaleTo(MODEL_SCALE) end
                
                -- Custom Model Visuals & Collision Disable
                for _, p in pairs(customModel:GetDescendants()) do
                    if p:IsA("BasePart") then 
                        p.Anchored = false
                        p.CanCollide = false -- Explicitly off for all custom parts
                        p.Massless = true 
                        
                        if p.Name == "ProjectorSight" and p.Parent and p.Parent.Name == "Base" then
                            p.Transparency = 1
                        else
                            p.Transparency = 0
                        end
                    end
                end
                
                customModel.Parent = mainModel
                local mainPart = weldModelInternally(customModel)
                
                if mainPart then
                    customModel:PivotTo(targetPart.CFrame * MODEL_OFFSET)
                    local mainWeld = Instance.new("WeldConstraint")
                    mainWeld.Part0 = mainPart
                    mainWeld.Part1 = targetPart
                    mainWeld.Parent = mainPart
                end
            end
        end
        
        -- 2. ORIGINAL MODEL CLEANUP
        for _, item in pairs(mainModel:GetDescendants()) do
            -- Ignore the new custom model parts (handled above)
            if not item:IsDescendantOf(customModel) then
                
                if item:IsA("BasePart") then
                    -- SightDot specific logic
                    if item.Name == "SightDot" then
                        for _, sg in pairs(item:GetChildren()) do
                            if sg:IsA("SurfaceGui") then
                                local frame = sg:FindFirstChild("Frame")
                                if frame then frame.Visible = false end
                            end
                        end
                    end

                    -- All original parts become invisible
                    item.Transparency = 1 

                    -- Collision Logic: ONLY the part named "Collision" stays on
                    if item.Name == "Collision" then
                        item.CanCollide = true
                    else
                        item.CanCollide = false
                    end
                    
                elseif item:IsA("Decal") or item:IsA("Texture") then
                    item.Transparency = 1
                end
                
            end
        end
    end
end

-- Initialization
itemsFolder.ChildAdded:Connect(function(child) 
    if child.Name == TARGET_MODEL_NAME then processPythonModel(child) end 
end)

for _, child in pairs(itemsFolder:GetChildren()) do 
    if child.Name == TARGET_MODEL_NAME then processPythonModel(child) end 
end
