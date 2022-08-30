classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Force < handle ...
    & matlab.mixin.SetGet ...
    & matlab.mixin.Drawable
  %% FORCE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Force()
      %% FORCE
      
      
      
      obj@handle();
      obj@matlab.mixin.SetGet();
      obj@matlab.mixin.Drawable();
      
    end
    
  end
  
  
  
  %% GENERAL METHODS
  methods
    
    function F = value(obj, bdy, t, x)
      %% VALUE
      %
      % F = VALUE(OBJ, BODY, T, X)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   T                 Scalar time.
      %
      %   X                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      % Outputs:
      %
      %   F                 6x1 array of forces on body.
      
      
      
      F = zeros(6, 1);
      
    end
    
    
    function vF = variation(obj, bdy, t, x, vx)
      %% VARIATION
      %
      % VF = VARIATION(OBJ, BODY, T, X, VX)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      %
      %   T                 Scalar time.
      %
      %   X                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      %   VX                State of kinematic variation with fields
      %                       zeta    6xV
      %                       eta     6xV
      %                       etadot  6xV
      %
      % Outputs:
      %
      %   VF                6xV variation of force for V variations.
      
      
      
      vF = zeros(6, size(vx.zeta, 2));
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
      
      
      
      % Create canvas
      obj.Canvas = [ ...
        quiver3( ...
            ax ...
          , NaN, NaN, NaN ...
          , NaN, NaN, NaN ...
          , 'LineStyle', '-' ...
          , 'Color', [ 0.301 , 0.745 , 0.933 ] ...
          , 'MaxHeadSize', 0.6 ...
          , 'AutoScale', 'off' ...
          , 'Tag', 'Moment' ...
        ) ...
        quiver3( ...
            ax ...
          , NaN, NaN, NaN ...
          , NaN, NaN, NaN ...
          , 'LineStyle', '-' ...
          , 'Color', [ 0.850 , 0.325 , 0.098 ] ...
          , 'MaxHeadSize', 0.8 ...
          , 'AutoScale', 'off' ...
          , 'Tag', 'Force' ...
        ) ...
      ];
      
    end
    
    
    function drawImpl(obj, bdy, t, x, varargin)
      %% DRAWIMPL
      
      
      
      % Get value of force in body coordinates
      F = transpose(adg(quat2tform(tform2quat(x.g)))) * value(obj, bdy, t, x);
      
      % Get rotation and position
      p = tform2trans(x.g);
      
      % Indices of forces
      ind = [ ...
          [ 1 ; 2 ; 3 ] ...
        , [ 4 ; 5 ; 6 ] ...
      ];
      
      % Loop over both couples
      for ic = 1:2
        % Get indices of couple
        ind_ = ind(:,ic);
        
        % Get force
        F_ = F(ind_);
        % Magnitude of force
        mF_ = norm(F_);
        if isclose(mF_, 0)
          mF_ = 1.0;
        end
        % Normalize the force
        F_ = F_ ./ mF_;
        
        % Update couple
        set( ...
            obj.Canvas(ic) ...
          , 'XData', p(1) - F_(1) ...
          , 'YData', p(2) - F_(2) ...
          , 'ZData', p(3) - F_(3) ...
          , 'UData', F_(1) ...
          , 'VData', F_(2) ...
          , 'WData', F_(3) ...
          , 'LineWidth', 1.5 + log(sqrt(mF_)) ...
        );
      end
      
    end
    
  end
  
end
