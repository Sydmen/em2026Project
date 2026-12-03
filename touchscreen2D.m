%https://software-dl.ti.com/msp430/msp430_public_sw/mcu/msp430/CapTIvate_Design_Center/1_83_00_08/exports/docs/users_guide/html/CapTIvate_Technology_Guide_html/markdown/ch_basics.html
%https://onlinedocs.microchip.com/oxy/GUID-7EC2A1B7-D9CD-4812-9F14-AE4A958E4C2F-en-US-8/GUID-38C48DF5-E6F2-443D-A3BC-19A5F46BC1F9.html
%https://www.sciencedirect.com/science/article/pii/S0304388625001676

%this is a model for the capacitance of a human body
capTouch = 1 * 10^-12;
capHuman = 100*10^-12;

%sensors connecting to the MCU
capParastic = 10*10^-12; % 10pF
capSensor = 100 * 10^-12; % 100pF

%basic values / get sim ready
epsilonNaught = 8.854*10^-12;
outOfTouch = capParastic + capSensor;
withTouch =  capParastic + capSensor + (capTouch*capHuman)/(capTouch + capHuman);

%sim values
fingerPosition = [5 5];
fingerRadius = 1*10^-2; % 1 cm
[X, Y] = meshgrid(1:10,1:10);

%for the animation / sim
dt = 0.05;
maxFrames = 100;
stopApproachFrame = 30;
screenDistance = 1e-3;

for frame = 1:maxFrames
   t = frame*dt;
   frameRatio = frame / stopApproachFrame;
    
   distanceFromFinger = ((X-fingerPosition(1)).^2+(Y-fingerPosition(2)).^2).^0.5;
    
   if frame <= stopApproachFrame
       fingerDistance = 0.1*(1 - frameRatio) + screenDistance*frameRatio; %have finger approach to screen distance
   end
   
   distanceMeters = distanceFromFinger * 10e-3;
   responseWidth = 1.5 * 10e-3; %this was obtained online (this and the next line)
   falloff = exp(-(distanceMeters.^2) / (2*responseWidth^2)); %idk where I even got this from
   capTouchSimulated = (epsilonNaught * (10e-3)^2) ./ fingerDistance .* falloff;

   noise = randn(10,10) .* capTouch * 0.1; %add noise. paper said 20% is what it should be at, so I assumed 10% noise to look nice
      
   capTotal = capParastic + capSensor + (capTouchSimulated*capHuman)./(capTouchSimulated + capHuman) + noise;
    
   imagesc(capTotal, [outOfTouch withTouch])
   colormap('hot');
   colorbar()
   title(sprintf("Frame %d", frame));
    
   pause(dt)

   fingerPosition = [3*cos(2.3*pi*t) 3*sin(pi*t)] + 5;
end