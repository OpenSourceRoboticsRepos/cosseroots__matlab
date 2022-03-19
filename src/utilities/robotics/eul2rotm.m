function R = eul2rotm(ang, seq)%#codegen
%% EUL2ROTM Euler-angles to rotation matrices
%
% R = EUL2ROTM(ANG, SEQ)
%
% Inputs:
%
%   ANG                     3xN array of euler angles
% 
%   SEQ                     1xN cell array of euler angle sequences
%
% Outputs:
%
%   R                       3x3xN array of rotation matrices



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-19
% Changelog:
%   2022-03-19
%       * Initial release



%% Parse arguments

% R = EUL2ROTM(ANG, SEQ)
narginchk(2, 2);

% EUL2ROTM(___)
% R = EUL2ROTM(___)
nargoutchk(0, 1);



%% Algorithm

% Ensure `ANGLES` is a 3xN array
ang = reshape(ang, 3, []);

nr = size(ang, 2);

% Ensure SEQ is a cell array
if ~iscell(seq)
  seq = {seq};
end
% Ensure SEQ is a 1xN cell array
if size(seq, 2) < nr
  seq = repmat(seq, 1, nr);
end

% Unit rotation matrix for all rotations
R = repmat(eye(3, 3), 1, 1, nr);

% Loop through each sequence
for ir = 1:nr
  % Get sequence
  seq_ = seq{ir};
  
  % Loop through each rotation of the sequence
  for iax = 1:numel(seq_)
    % Axis to rotate around
    ax = seq_(iax);
    % Rotation matrix for the given axis
    r = ax2rotm(ax, ang(iax,ir));
    
    % Check if rotation is intrinsic or not
    intrinsic = isupper(ax);
    
    % If the axis is given in capital, then it is intrinsic i.e., left-multiplied
    if intrinsic
      R(:,:,ir) = R(:,:,ir) * r;
      
    % Axis name given lower-case so it is extrinsic i.e., right-multiplied
    else
      R(:,:,ir) = r * R(:,:,ir);
      
    end
    
  end
  
end


end



function r = ax2rotm(ax, ang)
%% AX2ROTM



switch lower(ax)
  case 'x'
    r = rotx(ang);
    
  case 'y'
    r = roty(ang);
    
  otherwise
    r = rotz(ang);
    
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
