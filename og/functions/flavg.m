function out=flavg(data)
% average the emission spectra of an array of qysetup structures
% 
% data in avg and cor fields are, separately, averaged in the output 
% if called with no output, and with a single vector of qysetup structures
% as an argument, the vector is replaced with the averaged output in the
% caller's workspace.
% TODO: check if absorbance data exists and warn the user 
% See also: qysetup

% copy first element of data
avgdata=data(1);

% obtain average of all data elements
if(length(data) > 1)
    if(length(avgdata.raw ~= 0))
        for(i=2:length(data))
            avgdata.raw=avgdata.raw+interp1(data(i).emis_wl,data(i).raw,avgdata.emis_wl);
        end
        avgdata.raw=avgdata.raw/length(data);
    end
    if(length(avgdata.cor ~= 0))
        for(i=2:length(data))
            avgdata.cor=avgdata.cor+interp1(data(i).emis_wl,data(i).cor,avgdata.emis_wl);;
        end
        avgdata.cor=avgdata.cor/length(data);
    end
end

qyupdate(avgdata);

if(nargout == 1)
    out=avgdata;
elseif(nargout == 0)
    if( length(inputname(1)) ~= 0 )
        assignin('caller',inputname(1),avgdata)
    else
        error('Need a variable name to assign to.')
    end
end
    
