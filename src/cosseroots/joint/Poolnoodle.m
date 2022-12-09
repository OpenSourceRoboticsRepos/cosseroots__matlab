classdef Poolnoodle < Rod
  %% POOLNOODLE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Poolnoodle(name, varargin)
      %% POOLNOODLE
      
      
      narginchk(1, Inf);
      
      obj@Rod(name);
      
      d = 0.07;
      r = d / 2;
      A = pi * r ^ 2;
      J = diag(pi / 4 * r ^ 4 * [ 2 ; 1 ; 1 ]);
      
      E = 0.001 * 1e9;
      G  = shearmodulus(E, 1 / 4);

      rho = 950;
      
      obj.AllowedStrain        = [ 1 , 1 , 1 , 0 , 0 , 0 ];
      obj.BasisFunction        = LegendrePolynomial(2);
      obj.Length               = 1.0;
      obj.ReferenceStrain      = [ 0.0 , 0.0 , 0.0 , 1.0 , 0.0 , 0.0 ];
      
      obj.HookeanMatrix        = blkdiag( ...
          diag([ G , E , E ]) .* J ...
        , diag([ E , G , G ]) .* A ...
      );
      obj.DampingMatrix        = 5 * 1e-3 * obj.HookeanMatrix;
      obj.SpatialInertiaMatrix = blkdiag( ...
          rho .* J ...
        , rho .* A .* eye(3, 3) ...'Rad
      );
      
      setProperties(obj, nargin, name, varargin{:}, 'Name');
      
    end
    
  end
  
  
  
  %% CONCRETE IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function styleImpl(obj, h, varargin)
      %% STYLEIMPL
      
      
      set( ...
          findobj(findobj(h, 'Tag', 'Deformation'), 'Tag', 'Surface') ...
        , varargin{:} ...
      );
      
    end
    
    
    function hp = drawDeformationImpl(obj, ax, q, varargin)
      %% DRAWDEFORMATIONIMPL
      
      
      % Space of deformation
      s = linspace(0, 1, 17);
      
      % Reconstruct centerline
      T = reconstruction(obj, s, {q});
      
      % Get faces and vertices of visual shape
      [f, v] = visualShapeImpl(obj, T);
      
      % And create a patch object for the surface
      hp = patch( ...
          ax ...
        , 'Faces', f ...
        , 'Vertices', v ...
        , 'FaceColor', color('LightGray') ...
        , 'EdgeColor', color('DarkGray') ...
        , 'Tag', 'Surface' ...
        , 'Clipping', 'off' ...
      );
      
    end
    
    
    function redrawDeformationImpl(obj, h, q, varargin)
      %% REDRAWDEFORMATIONIMPL
      
      
      % Space of deformation
      s = linspace(0, 1, 17);
      
      % Reconstruct centerline
      T = reconstruction(obj, s, {q});
      
      % Obtain the new vertices
      [~, v] = visualShapeImpl(obj, T);
      
      % And update the surface object with the new vertices positions
      set( ...
          findobj(h, 'Tag', 'Surface') ...
        , 'Vertices', v ...
      );
      
    end
    
    
    function [f, v] = visualShapeImpl(obj, T)
      %% VISUALSHAPEIMPL
      
      
      % Number of faces
      nf = 7;
      
      % Geometric properties of swept cross section
      d = 0.04;
      r = d / 2;
      
      % Angle of circle to reconstruct shape
      theta = linspace(0, 2 * pi, nf + 1);
      theta = reshape(theta(1:end-1), [], 1);
      
      % Circular shape of rod in XY plane but in 3D
      XYZ = cat( ...
          2 ...
        , r * cos(theta) ...
        , r * sin(theta) ...
        , zeros(size(theta)) ...
      );
      
      % Transform vertices to not lie in the XY plane but in the YZ plane
      XYZ = circshift(XYZ, 1, 2);
      
      % Reconstruct shape
      [R, p] = tform2cart(T);
      ns = size(T, 3) - 1;
      
      % And sweep the shape along the path
      XYZ = sweep3(XYZ, p, R);
      
      % Reconstruct vertices from the XYZ surface coordinates
      v = permute(reshape(XYZ, nf * (ns + 1), 1, 3), [1, 3, 2]);
      
      % Faces of the circle
      f = 1:nf;
      
      % Pre-calculate some faces values
      fn = reshape(1:nf, [], 1);
      fnn = fn + nf;
      
      % Put all faces together
      f = [ ...
        ... % Bottom face
        f ; ...
        ... % Side faces
        [ ...
            reshape(permute([ fn , circshift(fn, -1) , circshift(fnn, -1), fnn ] + permute(nf * (0:(ns - 1)), [3, 1, 2]), [1, 3, 2]), [], 4) ...
          , NaN(nf * ns, size(f, 2) - 4) ...
        ] ; ...
        ... % Top faces
        f + nf * ns;
      ];
      
    end
    
  end
  
end
