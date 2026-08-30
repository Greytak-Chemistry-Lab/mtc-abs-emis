function varargout=uvplot_energy(varargin)
% same as uvplot but adds a top axis for energy
%
% OUT=UVPLOT(DATA,WAVELENGTH,[FIGHANDLE],[XLIMITS])
% plots absorbance curves from qysetup structure vector DATA. 
% WAVELENGTH is value (or vector of values) that will be marked 
% and listed in legend. FIGHANDLE may be specified, otherwise 
% it is obtained from GCF. XLIMITS may be specified, otherwise 
% default values are used. Returns structure containing handle 
% to the figure created. 
% 
% Adds a top axis in electron-volts
% See also: qysetup uvplot uvvis 
% TODO: uvplot should be vs wavelength with optional top axis in energy
% TODO: uvplot_energy should be vs energy with optional top axis in nm

% parameters
XLIMITS_DEFAULT=[200 900];
h=6.62607015e-34; % J-s
c=299792458; % m/s
q=1.602176634e-19;
eVnm=1e9*h*c/q;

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
ax_wl=gca;
for(i=1:length(data))
    out.handles(i)=plot(data(i).abs_wl,data(i).abs,'linewidth',1.0);
end
set(ax_wl,'xlim',xlimits);
set(ax_wl,'ylim',ylimits);
set(ax_wl,'Box','off')
% set(ax_wl,'Color','none')
% set(gca,'ticklength',[0.015 0.015],'fontsize',12,'color','none');


% lines
axes(ax_wl); % switch back to wavelength axes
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
[legend_h,object_h,plot_h,text_strings]=legend(legendcells,'Interpreter','none');

% for some resason the first time we call legend, above, it insists on
% using TeX interpreter so underscores create subscripts. If we call it
% again it works.
legend(legendcells,'Interpreter','none','location','Northeast');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Add energy axis
% it seems you have to set up the second axis after the legend has been
% created for the first one, or the axis incorrectly appears behind the
% background color.
ax_ev=axes(); % create new axes
set(ax_ev,'Color','none'); % transparent background
set(ax_ev,'XAxisLocation','top'); 
set(ax_ev,'YLim',[0 1]);
set(ax_ev,'YTick',[]); % get rid of y tick marks, we won't use
% we are going to have it automatically generate evenly spaced energy
% values over the range. Matlab will only accept increasing values, so we
% need to reverse the axis direction for this
set(ax_ev,'XDir','reverse');
set(ax_ev,'XLim',eVnm./flip(xlimits)); % get energe limits
ax_ev_XTickLabel=get(ax_ev,'XTickLabel'); % capture automatic tick labels (cell array)
ax_ev_XTick=get(ax_ev,'XTick'); % capture automatic tick locations (double array)
% now switch back to regular direction so we can choose wavelength
% positions at which these ticks and labels should appear
set(ax_ev,'XDir','normal');
set(ax_ev,'XLim',xlimits);
ax_ev_XTick=eVnm./flip(ax_ev_XTick); % convert tick locations to nm
ax_ev_XTickLabel=flip(ax_ev_XTickLabel); % re-order tick labels appropriately
set(ax_ev,'XTick',ax_ev_XTick); % install ticks
set(ax_ev,'XTickLabel',ax_ev_XTickLabel); % install ticks
line([1 1]*max(xlim),ylim,'Color','k');


out.legend={legend_h,object_h,plot_h,text_strings};
out.legendcells=legendcells;
out.ax_wl=ax_wl;
out.ax_ev=ax_ev;

if(nargout>0)
    varargout{1}=out;
end
