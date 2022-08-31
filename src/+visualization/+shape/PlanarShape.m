classdef PlanarShape < visualization.shape.Shape
  %% PLANARSHAPE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PlanarShape()
      %% PLANARSHAPE
      
      
      
      obj@visualization.shape.Shape();
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function varargout = perimeter(obj, varargin)
      %% PERIMETER
      
      
      
      % PERIMETER(OBJ)
      % PERIMETER(OBJ, ARG1, ...)
      narginchk(1, Inf);
      
      % PERIMETER(___)
      % XY = PERIMETER(___)
      % [X, Y] = PERIMETER(___)
      nargoutchk(0, 2);
      
      % Calculate perimeter in column vectors
      [x, y] = perimeterImpl(obj, varargin{:});
      
      % XY = PERIMETER(___)
      if nargout < 2
        varargout = { [ x , y ] };
        
      % [X, Y] = PERIMETER(___)
      else
        varargout = { x , y };
        
      end
      
    end
    
    
    function varargout = sweep3(obj, crv, drn, varargin)
      %% SWEEP3
      %
      % SWEEP3(CRV) sweeps the geometry object cross-section along a given path.
      %
      % SWEEP3(CRV, DRN) sweeps the geometry object's cross-section along a
      % given curve and uses the provided directors for local rotation.
      %
      % XYZ = SWEEP3(...) returns the swept curve.
      %
      % [X, Y, Z] = SWEEP3(...) returns separate arrays for X, Y, and Z
      % coordinates of the swept curve.
      %
      % Inputs:
      %
      %   CRV           3xN curve along which to sweep.
      %
      %   DRN           3x3xN array of directors used for glocal rotation of the
      %                 primtive's cross-section.
      %
      % Outputs:
      %   
      %   XYZ           NxNx3 array of XYZ coordinates of the swept curve.
      %
      %   X             NxNx1 array of X-coordinates of swept curve.
      %
      %   Y             NxNx1 array of Y-coordinates of swept curve.
      %
      %   Z             NxNx1 array of Z-coordinates of swept curve.
      
      
      
      % Create the shape in 3D by putting it in the XY plane
      shapexyz = permute(padarray(perimeter(obj, varargin{:}), 2, 0, 'post'), [2, 1, 3]);
      
      % Count number of shape points
      nshapes = size(shapexyz, 2);

      % Multi-dimensional math over pages ftw
      xyz = permute(repmat(permute(crv, [1, 3, 2]), [1, nshapes, 1]) + pagemult(drn, shapexyz), [2, 3, 1]);

      % SWEEP3(OBJ, ___)
      % XYZ = SWEEP3(OBJ, ___)
      if nargout < 2
        varargout{1} = xyz;
      
      % [X, Y, Z] = SWEEP3(OBJ, ___)
      else
        varargout{1} = xyz(:,:,1);
        varargout{2} = xyz(:,:,2);
        varargout{3} = xyz(:,:,3);
        
      end
      
    end
    
  end
  
end
