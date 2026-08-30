function varargout= QDSizeAndConc(varargin)
% returns QD size (radius) based on lowest energy exciton peak wavelength
%
% OUT=QDSizeAndConc(LAMBDAMAX,[absAt350nmOrAtLEEP],[AliquoteVolume],[SolventVolume],[StockVolume],[nmolWant])
% This function returns QD size based oon the lowest energy exciton peak
% value. It also can calculate the conc. of QDs in the cuvette as well as
% in the stock solution depending on the dilution factor and other given
% values.
% This function also can calculate the required volume of stock solution
% based the desired nano mol of QDs you want.
% Variables and their units
% lambdamax             = lowest energy exciton peak in nm 
% absAt350nmOrAtLEEP    = found from the instrument
% AliquoteVolume        = aliquote vol in cuvette in uL
% SolventVolume         = solvent vol in cuvette in mL
% StockVolume           = stock vol in mL
% nmolWant              = in nano mol of QD
%
% TODO: Clarify which model(s)/calibrations are being used.
% See also: "QD calc" iphone app

lambdamax=varargin{1};

if(nargin >=2)
    absAt350nmOrAtLEEP=varargin{2};
else
    absAt350nmOrAtLEEP=0;
end

if(nargin >=3)
    aliquoteVol=varargin{3};
else
    aliquoteVol=0;
end

if(nargin >=4)
    solventVol=varargin{4};
else
    solventVol=0;
end

if(nargin >=5)
    stockVol=varargin{5};
else
    stockVol=1;
end

if(nargin >=6)
    nmolWant=varargin{6};
else
    nmolWant=0;
end


% loads size to lowest energy exciton peak relations from different sources
load 'Z:\Moinul\QDSizeDet\polyfit';


% determines/finds the size (radius) of QDs based on their lowest energy exciton
% peak (lambdamax) using different polynomial fit

size_LeatherdaleMurray=polyfit.LeatherdaleMurray_size(dsearchn(polyfit.LeatherdaleMurray_wl,lambdamax))/10; % nm
size_nm.LeatherdaleMurray=size_LeatherdaleMurray;

size_Leatherdale=polyfit.Leatherdale_size(dsearchn(polyfit.Leatherdale_wl,lambdamax))/10; % nm
size_nm.Leatherdale=size_Leatherdale;

size_OldWorksheetWall=polyfit.OldWorksheetWall_size(dsearchn(polyfit.OldWorksheetWall_wl,lambdamax))/10; % nm
size_nm.OldWorksheetWall=size_OldWorksheetWall;

size_peng=polyfit.peng_size(dsearchn(polyfit.peng_wl,lambdamax))/10; % nm
size_nm.peng=size_peng;

size_wall=polyfit.wall_size(dsearchn(polyfit.wall_wl,lambdamax))/10; % nm
size_nm.wall=size_wall;

size_kuno=polyfit.kuno_size(dsearchn(polyfit.kuno_wl,lambdamax))/10; % nm
size_nm.kuno=size_kuno;

% for size from jasieniak approximation from sheprical wurtzite CdSe
% nanocrystals [valid for 2 to 8 nm particle diameter] 
% cite: J. Phys. Chem. C, Vol. 113, No. 45, 2009
jasieniakSize_func = @(E1S) (59.60816 - 0.54736*E1S + (1.8873e-3)*E1S^2 - (2.85743e-6)*E1S^3 + (1.62974e-9)*E1S^4); % here E1S is the first electronic transition in wavelength or LEEP - lowest energy exciton peak
jasieniakSize_dia = jasieniakSize_func(lambdamax);
if jasieniakSize_dia < 2
    size_nm.jasieniak = 0; 
elseif jasieniakSize_dia > 8
    size_nm.jasieniak = 0;
else
    size_nm.jasieniak = jasieniakSize_dia/2;
end

size_nm


%% uncomment your desired polyfit to work with
% size_use = size_nm.kuno;
% size_use = size_nm.wall;
% size_use = size_nm.peng;
% size_use = size_nm.OldWorksheetWall;
% size_use = size_nm.Leatherdale;
% size_use = size_nm.LeatherdaleMurray;
% size_use = size_nm.jasieniak;
size_use = 1.624; % MSNC499; the radius of an equivalent volume of shpere compared to 2.67 nm edge length of a tetrahedral pyramide
% size_use = 2.13/2; % MSNC435; I divided by 2 as we do not know the exact edge length
% size_use = 2.55/2; % MSNC479; I divided by 2 as we do not know the exact edge length


% below the size of the QDs were taken from the kuno_small_poly_fit only.
% You can change it as per your demand

extinctionCoeff_at350=1.438*1e26*(size_use/1e7)^3; % M^-1.cm^-1
cuvetteConc=absAt350nmOrAtLEEP/extinctionCoeff_at350; % M -> molar -> (mol/L)
stockConc=((solventVol+(aliquoteVol/1e3))/(aliquoteVol/1e3))*cuvetteConc; % M -> molar -> (mol/L)
stockAmount= (stockVol*stockConc)*1e6; % nmol
stockVolNeed=((nmolWant*1e-9)/stockConc)*1e6; % uL

if size_use == size_nm.kuno
    sizeEstimation=['QD Size (radius) = ' num2str(size_nm.kuno) ' nm, based on the lowest energy exciton peak at ' num2str(lambdamax,'%.1f') ' nm'];
    warning_msz='This script uses kuno_small_poly_fit to determine QD size!';
elseif size_use == size_nm.wall
    sizeEstimation=['QD Size (radius) = ' num2str(size_nm.wall) ' nm, based on the lowest energy exciton peak at ' num2str(lambdamax,'%.1f') ' nm'];
    warning_msz='This script uses poly_fit from wall to determine QD size!';
elseif size_use == size_nm.peng
    sizeEstimation=['QD Size (radius) = ' num2str(size_nm.peng) ' nm, based on the lowest energy exciton peak at ' num2str(lambdamax,'%.1f') ' nm'];
    warning_msz='This script uses peng_poly_fit to determine QD size!';
elseif size_use == size_nm.OldWorksheetWall
    sizeEstimation=['QD Size (radius) = ' num2str(size_nm.OldWorksheetWall) ' nm, based on the lowest energy exciton peak at ' num2str(lambdamax,'%.1f') ' nm'];
    warning_msz='This script uses poly_fit from OldWorksheetWall to determine QD size!';
elseif size_use == size_nm.Leatherdale
    sizeEstimation=['QD Size (radius) = ' num2str(size_nm.Leatherdale) ' nm, based on the lowest energy exciton peak at ' num2str(lambdamax,'%.1f') ' nm'];
    warning_msz='This script uses Leatherdale_poly_fit to determine QD size!';
elseif size_use == size_nm.LeatherdaleMurray
    sizeEstimation=['QD Size (radius) = ' num2str(size_nm.LeatherdaleMurray) ' nm, based on the lowest energy exciton peak at ' num2str(lambdamax,'%.1f') ' nm'];
    warning_msz='This script uses LeatherdaleMurray_poly_fit to determine QD size!';
elseif size_use == size_nm.jasieniak
    if ev(lambdamax) < 2
        cuvetteConc=0; stockConc=0; stockAmount=0;stockVolNeed=0;
    elseif ev(lambdamax) > 2.72
        cuvetteConc=0; stockConc=0; stockAmount=0;stockVolNeed=0;
    else
        extinctionCoeff_at_lambdamax=155507 + (6.67054e13)*exp(-1*(ev(lambdamax)/0.10551)); % M^-1.cm^-1
        cuvetteConc=absAt350nmOrAtLEEP/extinctionCoeff_at_lambdamax; % M -> molar -> (mol/L)
        stockConc=((solventVol+(aliquoteVol/1e3))/(aliquoteVol/1e3))*cuvetteConc; % M -> molar -> (mol/L)
        stockAmount= (stockVol*stockConc)*1e6; % nmol  
        stockVolNeed=((nmolWant*1e-9)/stockConc)*1e6; % uL
    end
    sizeEstimation=['QD Size (radius) = ' num2str(size_nm.jasieniak) ' nm, based on the lowest energy exciton peak at ' num2str(lambdamax,'%.1f') ' nm'];
    warning_msz='This script uses jasieniak_poly_fit to determine QD size!';
else
    sizeEstimation=['QD Size (radius) = ' num2str(size_use) ' nm, based on user input '];
    warning_msz='This script uses the particle radius based on user input!';
end

displayText1 = sizeEstimation;
displayText2 = ['QD Conc. in Cuvette = ' num2str(cuvetteConc*1e9,'%.1f') ' nM'];
displayText3 = ['QD Conc. in Stock = ' num2str(stockConc*1e6,'%.2f') ' uM'];
displayText4 = [num2str(stockVol,'%.3f') ' mL Stock solution contains ' num2str(stockAmount,'%.4f') ' nmol of QD'];
displayText5 = ['Take ' num2str(stockVolNeed,'%.1f') ' uL of Stock Solution to get ' num2str(nmolWant) ' nmol of QD'];


warning ([warning_msz, newline '         It also asumes, subjected QDs are WZ-quasi-spherical in shape.'])
% warning (['This script uses kuno_small_poly_fit to determine QD size!', newline '         It also asumes, subjected QDs are WZ-quasi-spherical in shape.'])
disp(displayText1)
disp(displayText3)
disp(displayText2)
disp(displayText4)
disp(displayText5)