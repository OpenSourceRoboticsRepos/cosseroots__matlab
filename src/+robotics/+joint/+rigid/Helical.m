classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Helical < robotics.joint.rigid.RigidJoint
  %% HELICAL
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Axis of deformation
    Axis (3, 1) double
    
    % Pitch of the axis
    Pitch (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Helical(varargin)
      %% HELICAL
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 0 + 1 ...
        , 'NQdot' , 0 + 1 ...
        , 'NQddot', 0 + 1 ...
        , 'Q0'    , robotics.state.joint(zeros(1, 1), zeros(1, 1), zeros(1, 1)) ...
      );
      
      % Set defaults
      set( ...
          obj ...
        , 'Axis'  , delta(1, 3) ...
        , 'Pitch', 1.0 ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = tform(rotm2quat(rotv2rotm(cat(1, q(1,:), repmat(obj.Axis, [ 1 , size(q, 2) ])))), obj.Pitch * obj.Axis .* q(1,:));
      
    end
    
    
    function canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
      
      
      
      % Deformation line of joint
      obj.Canvas = plot3( ...
          ax ...
        , NaN, NaN, NaN ...
        , 'LineStyle', '-' ...
        , 'Color', [ 0.333 , 0.333 , 0.333 ] ...
        , 'LineWidth', 3.5 ...
      );
      
    end
    
    
    function drawImpl(obj, t, g, q, varargin)
      %% DRAWIMPL
      
      
      
      [Rl, pl] = tform2cart(g);
      [Rr, pr] = tform2cart(tformmult(g, tform(obj, q)));
      
      % Corner points of axis
      Xa = [ pl(1,:) , pr(1,:) ];
      Ya = [ pl(2,:) , pr(2,:) ];
      Za = [ pl(3,:) , pr(3,:) ];
      
      % Set axis of joint
      set( ...
          obj.Canvas ...
        , 'XData', Xa ...
        , 'YData', Ya ...
        , 'ZData', Za ...
      );
      
    end
    
  end
  
end
