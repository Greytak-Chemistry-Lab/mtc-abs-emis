function out=uvsum(data1,data2)
% adds qysetup structure data2 to data1. 
% 
% If same number of structures in each argument, do pairwise addition. If
% data2 is a single spectrum, it is added to every spectrum in data1.
% wavelength points are taken from data1 in each case. data1 is the
% template for wavelength values in the result.
% 
% See also: qysetup uvvis uvdiff

out=data1;

% do it -- case for data1 and data2 are equal lengths
if(length(data1)==length(data2))
    for(i=1:length(out))
       out(i).abs=data1(i).abs+data2(i).absf(data1(i).abs_wl);
    end
elseif(length(data2)==1) % if data2 is a single spectrum
    for(i=1:length(out))
       out(i).abs=data1(i).abs+data2.absf(data1(i).abs_wl);
    end
else
    error('data2 should be single, or same size as data1.');
end

qyupdate(out);
