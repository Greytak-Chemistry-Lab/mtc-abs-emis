function varargout=flcopy(destination,newfldata)
% copies fluorescence data from one qysetup structure to another
%
% See also: qysetup

if(length(destination) ~= length(newfldata))
    error('Number of elements in origin and destination variables should be the same.')
end

for(i=1:length(newfldata))
    destination(i)=destination(1);
    destination(i).emisfile=newfldata(i).emisfile; 
    destination(i).emis_wl=newfldata(i).emis_wl;
    destination(i).raw=newfldata(i).raw;
    destination(i).cor=newfldata(i).cor;
end

qyupdate(destination);

if(nargout==1)
    varargout{1}=destination;
elseif(nargout==0)
    if( length(inputname(1)) ~= 0 )
        assignin('caller',inputname(1),destination)
    else
        error('Need a variable name to assign to.')
    end
else
    error('Wrong number of outputs.')
end
