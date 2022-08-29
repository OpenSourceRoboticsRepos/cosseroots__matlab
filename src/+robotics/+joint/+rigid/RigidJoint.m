classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) RigidJoint < robotics.joint.Joint
  %% RIGIDJOINT
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Joint space matrix
    S (6,:)
    
    % Time-derivative of joint-space matrix
    Sdot (6,:)
    
    % Force space matrix
    T (6,:)
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidJoint(varargin)
      %% RIGIDJOINT
      
      
      
      % Construct object
      obj@robotics.joint.Joint();
      
      % Set defaults
      set( ...
          obj ...
        , 'S'   , zeros(6, 0) ...
        , 'Sdot', zeros(6, 0) ....
        , 'T'   , eye(6, 6) ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Sealed )
    
    function g = tform(obj, q)
      %% TFORM
      
      
      
      % Backwards compatability
      if isstruct(q)
        q = q.q;
      end
      
      % Call specific joint implementation to obtain its transformation matrix
      g = tformImpl(obj, q);
      
    end
    
  end
  
  
  
  %% ABSTRACT METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, ~)
      %% TFORMIMPL
      
      
      
      g = tformunit();
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function hp = drawImpl(obj, ax, g, j, varargin)
      %% DRAWIMPL
      
      
      
      hp = hggroup('Tag', obj.Code);
      hpg = [ ...
          hggroup('Tag', 'Left') ...
        , hggroup('Tag', 'Deformation') ...
        , hggroup('Tag', 'Right') ...
      ];
      set(hpg, 'Parent', hp);
      
      % Convert transformations into local coordinates
      [Rl, pl] = tform2cart(g);
      [Rr, pr] = tform2cart(tformmult(g, tform(obj, j)));
      
      % Deformation positions
      pd = [ pl , pr ];
      
      % Directors of left and right side
      for id = 1:3
        hp_ = quiver3( ...
            ax ...
          , pl(1), pl(2), pl(3) ...
          , Rl(1,id), Rl(2,id), Rl(3,id) ...
          , 'Color', evec(id) ...
          , 'LineStyle', '--' ...
          , 'AutoScale', 'off' ...
        );
        set(hp_, 'Parent', hpg(1));
        
        hp_ = quiver3( ...
            ax ...
          , pr(1), pr(2), pr(3) ...
          , Rr(1,id), Rr(2,id), Rr(3,id) ...
          , 'Color', evec(id) ...
          , 'LineStyle', '-' ...
          , 'AutoScale', 'off' ...
        );
        set(hp_, 'Parent', hpg(3));
        
      end
      
      % Deformation
      hp_ = plot3( ...
          ax ...
        , pd(1,:), pd(2,:), pd(3,:) ...
        , 'LineStyle', '-' ...
        , 'Color', [ 0.00 , 0.00 , 0.00 ] ...
      );
      set(hp_, 'Parent', hpg(2));
      
    end
    
  end
  
end
