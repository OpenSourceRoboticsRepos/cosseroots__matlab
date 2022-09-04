classdef RigidJoint < robotics.joint.Joint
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
    
    function n = narginImpl(obj)
      %% NARGINIMPL
      
      
      
      % DRAW(OBJ, T, G, Q)
      n = 3;
      
    end
    
    
%     function canvasImpl(obj, ax, t, g, q)
%       %% CANVASIMPL
%       
%       
%       
%       % If body has a visual shape defined
%       if ~isempty(obj.VisualShape)
%         % Create a transformation group for the visual shape
%         obj.Canvas = hgtransform(ax);
%         
%         % Set up the visual shape's canvas
%         canvas(obj.VisualShape, ax, q);
%         
%         % Update the visual shape's parent
%         set(obj.VisualShape.Canvas, 'Parent', obj.Canvas);
%         
%       end
%       
%     end
%     
%     
%     function drawImpl(obj, t, g, q)
%       %% DRAWIMPL
%       %
%       % DRAWIMPL(OBJ, T, G, Q, ___)
%       
%       
%       
%       % If body has a visual shape defined
%       if ~isempty(obj.Canvas)
%         % Draw the joint with its updated configuration
%         draw(obj.VisualShape, q);
%         
%         % Change transformation of the shape to be at the given coordinates
%         set(obj.Canvas, 'Matrix', tform2tmat(g));
%         
%       end
%       
%     end
    
  end
  
end
