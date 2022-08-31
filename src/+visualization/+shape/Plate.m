classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Plate < visualization.shape.PlanarShape
  %% PLATE
  %
  % PLATE(WIDTH, HEIGHT)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    Width (1,1) double
    
    Height (1,1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Plate(w, h)
      %% PLATE
      
      
      
      obj@visualization.shape.PlanarShape();
      
      set( ...
          obj ...
        , 'Width', w ...
        , 'Height', h ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.Plate(1.0, 1.0);
      
    end
    
    
    function obj = square(w)
      %% SQUARE
      
      
      
      % SQUARE(W)
      narginchk(1, 1);
      
      % SQUARE(___)
      % OBJ = SQUARE(___)
      nargoutchk(0, 1);
      
      obj = visualization.shape.Plate(w, w);
      
    end
    
  end
  
  
  
  %% GEOMETRY METHODS
  methods ( Access = protected )
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Adjust coordinates: scale, rotate, shift
      v = obj.Scale .* cat( ...
              2 ...
            , obj.Width  / 2 .* [ +1 ; -1 ; -1 ; +1 ; +1 ] ...
            , obj.Height / 2 .* [ +1 ; +1 ; -1 ; -1 ; +1 ] ...
          );
      
    end
    
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = [ 1 , 2 , 3 , 4 ];
      
    end
    
%     
%     function canvasImpl(obj, ax, varargin)
%       %% CANVASIMPL
%       
%       
%       
%       % Create canvas
%       obj.Canvas = patch( ...
%           ax ...
%         , 'Faces', 1:4 ...
%         , 'Vertices', NaN(4, 2) ...
%         , 'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
%         , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
%         , 'LineWidth', 1.5 ...
%       );
%       
%     end
%     
%     
%     function drawImpl(obj, p, R, varargin)
%       %% DRAWIMPL
%       
%       
%       
%       % Adjust coordinates: scale, rotate, shift
%       XY = p + ...
%         + R * ( obj.Scale .* cat( ...
%             1 ...
%           , obj.Width  * [ -1 , +1 , +1 , -1 ] ...
%           , obj.Height * [ +1 , +1 , -1 , -1 ] ...
%         ) ./ 2 ...
%       );
%       
%       % Update canvas
%       set( ...
%           obj.Canvas ...
%         , 'Vertices', transpose(XY) ...
%       );
%       
%     end
    
  end
  
end
