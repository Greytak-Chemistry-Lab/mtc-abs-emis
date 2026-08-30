function [conc_optimized, RMSD] = uv_dconv_w_fminsearch(conc_guess,my_components,fit_range,myspectra,varargin)
% [CONC_OPTIMIZED, RMSD] = UV_DCONV_W_FMINSEARCH(CONC_GUESS,MY_COMPONENTS,FIT_RANGE,MYSPECTRA) 
% is designed to deconvolute a set of uv-vis spectra (with qysetup
% structure) into its individual components. The exctinction coefficient
% spectra of the individual components are fed as my_components, which is
% also a qysetup structure. 
% Here, 
% conc_guess    = guess concentration values in M for each individual components
%                 i.e., conc_guess = [76 76]*1e-6; % uM
% my_components = extinction coefficient spectra of each individual
%                 components in 1/(M.cm) in qysetup structure. Here, my_components(i).abs
%                 is actually a extinction coefficient spectra
% fit_range     = the range of wavelengths in nm that you want to fit. 
%                 the smaller the fit_range is the better. 
% myspectra     = your measured absorption spectra (you can use a set of absorbance spectra with qysetup structure)
% varargin{1}   = number of fit iteration (optional)
%
% the advantage of using this script over using lsqnonneg matrix math is
% that it allows users to start with a reasonable guess conc values, which
% yields better fit results in many cases. 
%
% Caution:
%  1. this function will give reasonably good fit results for 1-4/5
%     components.
%  2. This function does not do any baseline correction. So, if you have
%     scattering in the absorbance, it is better if you feed a baseline
%     corrected data.
%  3. If you have a noisy my_components data set, it is better to smooth
%     your data before feeding in here, as this function does not use any
%     continuous equatuation.
%
% Dependency:
%     uvcut
%
% v1 = created by Moinul (September 2025)
% list major updates info in here. 

% an example script is:
% myspectra = uvvis('MI2-142 Mixing MSNC499 with JB IONC.csv');
% myspectra = myspectra(3);
% conc_guess = [76 76]*1e-6;
% fit_range = [400 600];
% load magnetMix_e.mat
% my_compnents_for_fit = [1 2]; % 1=MSNC499, 2=IONC,
% my_components=magnetMix_e(my_compnents_for_fit);
% [conc_optimized, RMSD] = uv_dconv_w_fminsearch(conc_guess,my_components,fit_range,myspectra,10);


    % checking if the guess concentration has the right structure
    if length(conc_guess) ~= length(my_components)
        error('The length of guss conc is not same as the length of my_component. Fix it!')
        return;
    end
    
    if nargin == 5
        fit_iteration = varargin{1};
        % it will optimize fit_iteration times before giving an optimized
        % results, if you need more precision, you can increase the
        % fit_iteration values
    elseif nargin <= 4
        fit_iteration = 1;
    else
        error('Too manu imputs')
        return;
    end
    
    % making the my_component structure similar length as myspectra
    for j = 1:length(my_components)
        my_components(j).abs = interp1(my_components(j).abs_wl,my_components(j).abs,myspectra(1).abs_wl, 'spline', 'extrap');
        my_components(j).abs_wl = myspectra(1).abs_wl;
    end
    my_components = uvcut(my_components,fit_range);
    
    % analyzing the data for one-by-one spectrum
    for i = 1:length(myspectra)

        % shorting the data only within the fit range
        myspectra_i = uvcut(myspectra(i),fit_range); 
        
        % if the my_components does not have the same wavelength vectors as
        % myspectra, then this loop will take care of this 
        for j = 1:length(my_components)
            myvar_str{j} = ['x(' num2str(j) ')'];
        end
        
        % setting the error function
        myerror = @(varargin) squared_error_calc(my_components,myspectra_i, varargin{:});

        myfitfunction_str = ['myfitfunction=@(x) myerror(' strjoin(myvar_str, ',') ');'];
        eval(myfitfunction_str);

        conc_optimized(i,:) = conc_guess; % mol/L

        for k = 1:fit_iteration
            % it will optimize fit_iteration times before giving an optimized
            % results, if you need more precision, you can increase the fit_iteration
            % values
            mysolution = conc_optimized(i,:); % mol/L
            [mysolution, squared_error] = fminsearch(@(x) myfitfunction(x), mysolution, optimset('MaxFunEvals', 1e8));    
            conc_optimized(i,:) = mysolution; % mol/L
            RMSD(i,1) = squared_error / length(myspectra_i.abs); % AU per data points
        end
    end
end


% an in-house function to calculate squared error for each individual spectra
function squared_error = squared_error_calc(my_components,myspectra_i,varargin)
    % Penalty for negative concentrations
    if any(cell2mat(varargin) < 0)
        squared_error = norm(myspectra_i.abs)^2; % Large penalty for negative concentration
    else
        % if all the conc are positive then find true squared error
        for i = 1:length(my_components)
            conc_guess_i = varargin{i};
            indv_fit_abs(:,i) = my_components(i).abs.*conc_guess_i;
        end
        total_abs = sum(indv_fit_abs,2); % linear combination of absorbance
        squared_error = norm(myspectra_i.abs - total_abs)^2;
    end
end