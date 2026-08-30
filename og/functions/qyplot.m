function out=qyplot(varargin)
% Generates overlaid absorption and emission plots useful in relative QY calcs
%
% QYPLOT(THEDOTS,REF,[MYWL],[MYFIG])
% THEDOTS and REF are the sample (e.g. quantum dots) of interest and data
% for a reference standard measured under identical conditions.
%
% MYWL is an optional excitation wavelength; absorbance at MYWL and the total
% integrated emission peak area (from cor field) are displayed in the
% legend.
% MYFIG is an optional figure number
% output is 2-element vector containing axes handles
% See also: qysetup uvbase
% TODO: Add property list for limits

%% initialize
thedots=varargin{1};
ref=varargin{2};
if( nargin >= 3 )
    mywl=varargin{3};
else
    mywl=0;
end
if(nargin == 4)
    myfig=varargin{4};
else
    myfig=gcf;
end

figure(myfig); clf(myfig);
hold off;

% wl_path=fullfile(abgroot,'data\uvvis\uvvis_wl.mat');
% wl=getfield(load(wl_path),'wl');

%% plot abs
figure(myfig);plot(thedots(1).abs_wl,thedots.abs,'k-',ref.abs_wl,ref.abs,'k:');
ax1=gca;
set(ax1,'xlim',[350 750],'Box','off');
set(ax1,'ylim',[0 max(ylim)]);
ylabel('Absorbance / AU')

%% indicate mywl
if(mywl ~=0)
    line([mywl mywl],[0 1*max(ylim)],'Color','r');
end

%% legend
legend([texlabel(inputname(1),'literal') ', abs=' num2str(thedots.absf(mywl),'%.4f') ...
           ', area=' num2str(trapz(thedots.emis_wl,thedots.cor),'%.2e')], ...
       [texlabel(inputname(2),'literal') ', abs=' num2str(ref.absf(mywl),'%.4f') ...
           ', area=' num2str(trapz(ref.emis_wl,ref.cor),'%.2e')], ...
       'Location','NorthEast');

%% plot emis
hold on;
ax2=axes();
plot(ax2,thedots(1).emis_wl,thedots.cor,'b-',ref.emis_wl,ref.cor,'b:')
set(ax2,'xlim',[350 750],'ylim',[0 1.3*max(ylim)], ...
    'Yaxislocation','right','Color','none','Box','off','ycolor','b');
ylabel('Emission Intensity')

out(1)=ax1;
out(2)=ax2;



