function varargout=uvplot(varargin)
% plots absorbance curve(s) from qysetup structure (single or vector) 
%
% OUT=UVPLOT(DATA,WAVELENGTH,[FIGHANDLE],[XLIMITS])
% WAVELENGTH is value (or vector of values) that will be marked 
% and listed in legend. FIGHANDLE may be specified, otherwise 
% it is obtained from GCF. XLIMITS may be specified, otherwise 
% default values are used. 
% Note that if FIGHANDLE is not given, plots are added to current figure,
% but if it is given, it clears the specified figure first.
% Returns structure OUT with fields: 
% - fighandle: figure handle
% - handles: handles to Line objects for traces in the figure
% - legend: legend object returned by 'legend' command (updated 2025-12-20)
% - legendcells: cell array with legend text (note redundant with legend.String)
%
% See also: qysetup uvvis uvplot_energy
% TODO: modify this and uvplot to use property-value pairs 
% TODO: uvplot should be vs wavelength with optional top axis in energy
% TODO: uvplot_energy should be vs energy with optional top axis in nm

% parameters
XLIMITS_DEFAULT=[200 900];

% initialization
data=varargin{1};
if( nargin >= 2 )
    mywl=varargin{2};
else
    mywl=0;
end
if(nargin >= 3)
    myfig=varargin{3};
    out.fighandle=figure(myfig);
    clf;
else
    out.fighandle=gcf;
end
if(nargin >=4)
    xlimits=varargin{4};
else
    xlimits=XLIMITS_DEFAULT;
end

% old ways to get wavelength data -- deprecated
% wl=getfield(load(wl_path),'wl');
% wl=data(1).abs_wl;

% baseline correction -- generally not used since we can't assume which
% range is appropriate to establish baseline
% data=uvbase(data);

% establish appropriate y scale by examining range within limits for each
% spectrum
ylimits(1:2)=0;
for(i=1:length(data))
ylimits(2)=max([ylimits(2) max(data(i).absf(xlimits(1):xlimits(2)))]);
end
ylimits(1)=ylimits(1)-0.1*(ylimits(2)-ylimits(1));
% disp(ylimits)
ylimits(2)=ylimits(2)+0.1*(ylimits(2)-ylimits(1));

% do it

% comment out new figure commands; we'll use existing current axes... allows
% uvplot to be used in subplot() environments 
% out=figure(myfig);clf;
% axes();
hold all;
for(i=1:length(data))
    out.handles(i)=plot(data(i).abs_wl,data(i).abs,'linewidth',1.0);
end
set(gca,'xlim',xlimits);
set(gca,'ylim',ylimits);
set(gca,'box','on')
% set(gca,'ticklength',[0.015 0.015],'fontsize',12,'color','none');

% lines
line(xlim,[0 0],'Color','k');
if(mywl ~= 0)
    for(i=1:length(mywl))
        line([mywl(i) mywl(i)],ylim,'Color','r');
    end
end

% legend
for(i=1:length(data))
    legendcells(i)={[data(i).absfile]};
    if(mywl ~=0)
        for(j=1:length(mywl))
            legendcells(i)={[char(legendcells(i)) '; ' num2str(mywl(j)) 'nm: ' num2str(data(i).absf(mywl(j)),'%.4f')]};
        end
    end
end
my_legend_object=legend(legendcells,'Interpreter','none');

% for some resason the first time we call legend, above, it insists on
% using TeX interpreter so underscores create subscripts. If we call it
% again it works.
legend(legendcells,'Interpreter','none','location','Northeast');

out.legend=my_legend_object;
out.legendcells=legendcells;

if(nargout>0)
    varargout{1}=out;
end


