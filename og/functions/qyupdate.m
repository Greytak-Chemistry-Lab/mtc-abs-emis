function out=qyupdate(oldvar)
% Update existing qysetup structure: field names/order, function handles
%
% QYUPDATE(OLDVAR)
% Updates old qysetup-type structures by filling out QYSETUP template
% with existing data from structure scalar or vector OLDVAR, providing 
% consistent fields/field ordering, and also creating absf and corf 
% function handles. Note that this MODIFIES (clobbers!) existing OLDVAR
% in the caller workspace.
% See also: qyupdate yvsxf struct

for(i=1:length(oldvar))
    
    % create shiny new qysetup structure with fields in the proscribed
    % order
    newvar(i)=qysetup;

    % enumerate the fields present in the old structure (this will include
    % ones we don't have in the new structure, if any)
    oldfields=fields(oldvar);

    % copy the values of each field in the old structure into the new one
    for(j=1:length(oldfields))
        newvar(i).(oldfields{j})=oldvar(i).(oldfields{j});
        % reshape vectors of type double into columns for consistency
        if(isa(newvar(i).(oldfields{j}),'double') && length(newvar(i).(oldfields{j})) ~= 0)
            newvar(i).(oldfields{j})=reshape(newvar(i).(oldfields{j}),length(newvar(i).(oldfields{j})),1);
        end
    end
    
    % clean up abs spectra
    if( length(newvar(i).abs) ~= 0 )
        % provide a wavelength scale for abs spectra if none is available:
        % chiefly required for old UVVIS data from MIT recorded on HP instr.
        if( length(newvar(i).abs_wl) == 0 )
            wl_path=my_wl_path;
            newvar(i).abs_wl=getfield(load(wl_path),'wl');
        end
        % put data in order from shortest to longest wavelength
        if(newvar(i).abs_wl(end) < newvar(i).abs_wl(1))
            newvar(i).abs_wl=flipud(newvar(i).abs_wl);
            newvar(i).abs=flipud(newvar(i).abs);
        end
        % (re-)generate function handle to describe abs data
        newvar(i).absf=yvsxf(newvar(i).abs_wl,newvar(i).abs);
    end
    
    % clean up emission data
    if( ~isempty(newvar(i).emis_wl) )
        % put data in order from shortest to longest wavelength
        if( newvar(i).emis_wl(end) < newvar(i).emis_wl(1) )
            newvar(i).emis_wl=flipud(newvar(i).emis_wl);
            if( ~isempty(newvar.cor) )
                newvar(i).cor=flipud(newvar(i).cor);
            end
            if( ~isempty(newvar.raw) )
                newvar(i).raw=flipud(newvar(i).raw);
            end
        end
        % (re-)generate function handle to describe emission data
        if( length(newvar(i).cor) ~= 0 )
            newvar(i).corf=yvsxf(newvar(i).emis_wl,newvar(i).cor);
        elseif( length(newvar(i).raw) ~= 0 )
            newvar(i).corf=yvsxf(newvar(i).emis_wl,newvar(i).raw);
        end
    end

end

if( length(inputname(1)) ~= 0 )
    assignin('caller',inputname(1),newvar)
else
    error('Need a variable name to assign to.')
end


