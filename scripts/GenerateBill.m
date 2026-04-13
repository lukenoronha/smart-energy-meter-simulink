function GenerateBill(simOut)
% GenerateBill
% Reads Energy_Out, Bill_Out (timeseries) created by the Simulink

if nargin < 1
    % No input argument, try to get from base workspace
    if evalin('base','exist(''Energy_Out'',''var'') && exist(''Bill_Out'',''var'')')
        Energy_Out = evalin('base','Energy_Out');
        Bill_Out   = evalin('base','Bill_Out');
        energy_kWh = extractLastValue(Energy_Out);
        bill_rs    = extractLastValue(Bill_Out);
    elseif evalin('base','exist(''simOut'',''var'')')
        simOut = evalin('base','simOut');
        if isprop(simOut,'Energy_Out') && isprop(simOut,'Bill_Out')
            energy_kWh = extractLastValue(simOut.Energy_Out);
            bill_rs    = extractLastValue(simOut.Bill_Out);
        else
            error('simOut does not contain Energy_Out and Bill_Out.');
        end
    else
        error(['Energy_Out and Bill_Out not found in base workspace. ',...
               'Or pass simOut simulation output as input argument.']);
    end
else
    % Input simOut provided programmatically
    if isprop(simOut,'Energy_Out') && isprop(simOut,'Bill_Out')
        energy_kWh = extractLastValue(simOut.Energy_Out);
        bill_rs    = extractLastValue(simOut.Bill_Out);
    else
        error('simOut does not contain Energy_Out and Bill_Out.');
    end
end

%% Slab‑breakdown for display
slabLimits = [50 100 200 300];                % kWh break‑points
rates2025  = [4.80 7.35 8.35 8.85 10.15];    % ₹/kWh FY‑25

units  = energy_kWh;
charge = 0;  prev = 0;
breakdown = zeros(1,numel(rates2025));

for k = 1:numel(slabLimits)
    slabUnits = min(units, slabLimits(k)-prev);
    if slabUnits>0
        breakdown(k) = slabUnits*rates2025(k);
        charge       = charge + breakdown(k);
        units        = units - slabUnits;
    end
    prev = slabLimits(k);
end
if units>0                    % above last slab
    breakdown(end) = breakdown(end) + units*rates2025(end);
    charge         = charge + units*rates2025(end);
end

%% Customer & Period Details
cust.name     = "USER";
cust.accNo    = "1234567890";
cust.meterNo  = "MES‑987654";
cust.address  = "Mangaluru, Karnataka – 575 001";

periodStart   = datetime(2025,5,1);                
periodEnd     = periodStart + calmonths(1) - seconds(1);
billDate      = periodEnd + days(1);
dueDate       = billDate  + days(14);

%% Print the Bill to Command Window
line = @(c) disp(repmat(c,1,60));
cl   = @(fmt,varargin) disp(sprintf(fmt,varargin{:}));

line('-');
cl('            MANGALORE ELECTRICITY SUPPLY COMPANY LTD');
cl('            MESCOM – Monthly Electricity Bill (2025)');
line('-');
cl('Consumer Name   : %s', cust.name);
cl('Account Number  : %s', cust.accNo);
cl('Meter Number    : %s', cust.meterNo);
cl('Address         : %s', cust.address);
cl('Billing Period  : %s  →  %s', datestr(periodStart,'dd‑mmm‑yyyy'), ...
                                      datestr(periodEnd  ,'dd‑mmm‑yyyy'));
cl('Bill Date       : %s', datestr(billDate,'dd‑mmm‑yyyy'));
cl('Due Date        : %s', datestr(dueDate ,'dd‑mmm‑yyyy'));
line('-');
cl('Energy Consumed : %8.2f  kWh', energy_kWh);
line('-');
cl('Slab‑wise Charges:');
prev = 0;  remaining = energy_kWh;
for k = 1:numel(slabLimits)
    slabUnits = min(remaining, slabLimits(k)-prev);
    if slabUnits>0
        cl('  %3d – %3d  units @ Rs%5.2f : Rs %7.2f', ...
            prev+1, slabLimits(k), rates2025(k), breakdown(k));
        remaining = remaining - slabUnits;
    end
    prev = slabLimits(k);
end
if remaining>0
    cl('  > %3d units   @ Rs%5.2f : Rs %7.2f', ...
        slabLimits(end), rates2025(end), breakdown(end));
end
line('-');
cl('NET PAYABLE     : Rs %.2f', bill_rs);
line('-');
cl('PLEASE PAY ON OR BEFORE %s', upper(datestr(dueDate,'dd‑mmm‑yyyy')));
line('-');

end

function val = extractLastValue(data)
% Helper to extract the last value from various data types

if isa(data, 'timeseries')
    val = data.Data(end);
elseif isnumeric(data) && isvector(data)
    val = data(end);
else
    error('Unsupported data type for Energy_Out or Bill_Out.');
end
end
