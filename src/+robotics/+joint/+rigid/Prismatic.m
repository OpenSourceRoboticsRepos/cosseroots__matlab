classdef Prismatic < robotics.joint.rigid.RigidJoint
  %% PRISMATIC
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Axis of deformation
    Axis (3, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Prismatic(varargin)
      %% PRISMATIC
      
      
      
      % Construct object
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 1 + 0 ...
        , 'NQdot' , 1 + 0 ...
        , 'NQddot', 1 + 0 ...
        , 'Q0'    , robotics.state.joint(zeros(1, 1), zeros(1, 1), zeros(1, 1)) ...
        , 'VisualShape', struct( ...
            'Pin'    , viz.body.Cuboid('Width', 0.05, 'Depth', 0.05, 'Height', 1.00) ...
          , 'Bearing', viz.body.Cuboid('Width', 0.10, 'Dept', 0.10, 'Height', 0.10) ...
        ) ...
      );
      
      % Set defaults
      set( ...
          obj ...
        , 'Axis', delta(1, 3) ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = trans2tform(obj.Axis .* q(1,:));
      
    end
    
    
    function q = randQImpl(obj)
      %% RANDQIMPL
      
      
      
      q = randbnd([ -1.0 , +1.0 ], [ 1 , 1 ]);
      
    end
    
    
    function h = drawImpl(obj, ax, t, g, q)
      %% DRAWIMPL
      
      
      
      % Group for joint's components
      h = hgtransform(ax, 'Tag', obj.Code, 'Matrix', tform2tmat(g));
      
      % Get transformation of right side
      gj = tform(obj, q);
      
      % Draw shaft
      hp = draw(obj.VisualShape.Pin, ax, 'Tag', 'Pin');
      % Fix XYZ coordinates of vertices to match those of the joint's axis
      set( ...
          hp ...
        , 'Vertices', circshift(get(hp, 'Vertices') + repmat([0.0, 0.0, 0.50], 8, 1), find(obj.Axis), 2) ...
      );
      set(hp, 'Parent', h);
      
      % Draw bearing
      hbr = hgtransform(ax, 'Tag', 'BearingTransformation', 'Parent', h, 'Matrix', tform2tmat(gj));
      hb = draw(obj.VisualShape.Bearing, ax, 'Tag', 'Bearing');
      % Fix XYZ coordinates of vertices to match those of the joint's axis
      set( ...
          hb ...
        , 'Vertices', circshift(get(hb, 'Vertices'), find(obj.Axis), 2) ...
      );
      set(hb, 'Parent', hbr);
      
    end
    
    
    function redrawImpl(obj, h, t, g, q)
      %% REDRAWIMPL
      
      
      
      set(h, 'Matrix', tform2tmat(g));
      set(findobj(h, 'Tag', 'BearingTransformation'), 'Matrix', tform2tmat(tform(obj, q)));
      
    end
    
    
%     function h = drawImpl(obj, ax, t, g, q)
%       %% DRAWIMPL
%       
%       
%       
%       % Global transformation of the joint
%       h = hgtransform(ax, 'Matrix', tform2tmat(g));
%       
%       % Local transformation of the joint's deformation and its right hand side
%       gj = tform(obj, q);
%       hr = hgtransform(ax, 'Parent', h, 'Matrix', tform2tmat(gj));
%       
%       % Draw the joint's components
%       hl = drawLeftAttachmentImpl(obj, ax, t, q);
%       hr_ = drawRightAttachmentImpl(obj, ax, t, q);
%       
%       % Assign drawn components to their parent transformation
%       set(hr_, 'Parent', hr);
%       set(hl, 'Parent', h);
%       
%     end
%     
%     
%     function h = drawLeftAttachmentImpl(obj, ax, t, q)
%       %% DRAWLEFTATTACHMENTIMPL
%       
%       
%       
%       % Faces and vertices of a unit cuboid centered at (0,0,0)
%       v = [ ...
%         -1.0 , +1.0 , -1.0 ; ...
%         +1.0 , +1.0 , -1.0 ; ...
%         +1.0 , -1.0 , -1.0 ; ...
%         -1.0 , -1.0 , -1.0 ; ...
%         -1.0 , +1.0 , +1.0 ; ...
%         +1.0 , +1.0 , +1.0 ; ...
%         +1.0 , -1.0 , +1.0 ; ...
%         -1.0 , -1.0 , +1.0 ; ...
%       ] / 2;
%       
%       f = [ ...
%         1 , 2 , 3 , 4 ; ...
%         1 , 2 , 6 , 5 ; ...
%         2 , 3 , 7 , 6 ; ...
%         3 , 4 , 8 , 7 ; ...
%         4 , 1 , 5 , 8 ; ...
%         5 , 6 , 7 , 8 ; ...
%       ];
%       
%       % Dimensions of the joint
%       wdh = [ 0.1 , 0.1 , 2.0 ];
%       
%       % Shift vertices such that cuboid is on the XY-plane and scale to
%       % represent the joint length
%       v = ( v + repmat([ 0.0 , 0.0 , 0.5], 8, 1) ) .* repmat(wdh ./ 2, 8, 1);
%       % And make sure they lie in the right plane
%       v = circshift(v, find(obj.Axis), 2);
%       
%       % Draw
%       h = patch( ...
%           ax ...
%         , 'Faces', f ...
%         , 'Vertices', v ...
%         , 'FaceColor', color('Fuchsia') ...
%         , 'EdgeColor', color('Tamarillo') ...
%       );
%       
%     end
%     
%     
%     function h = drawRightAttachmentImpl(obj, ax, t, q)
%       %% DRAWRIGHTATTACHMENTIMPL
%       
%       
%       
%       % Faces and vertices of a unit cuboid centered at (0,0,0)
%       v = [ ...
%         -1.0 , +1.0 , -1.0 ; ...
%         +1.0 , +1.0 , -1.0 ; ...
%         +1.0 , -1.0 , -1.0 ; ...
%         -1.0 , -1.0 , -1.0 ; ...
%         -1.0 , +1.0 , +1.0 ; ...
%         +1.0 , +1.0 , +1.0 ; ...
%         +1.0 , -1.0 , +1.0 ; ...
%         -1.0 , -1.0 , +1.0 ; ...
%       ] / 2;
%       
%       f = [ ...
%         1 , 2 , 3 , 4 ; ...
%         1 , 2 , 6 , 5 ; ...
%         2 , 3 , 7 , 6 ; ...
%         3 , 4 , 8 , 7 ; ...
%         4 , 1 , 5 , 8 ; ...
%         5 , 6 , 7 , 8 ; ...
%       ];
%       
%       % Dimensions of the joint
%       wdh = [ 0.2 , 0.2 , 0.2 ];
%       
%       % Scale vertices of right side
%       v = v .* repmat(wdh ./ 2, 8, 1);
%       % And make sure they lie in the right plane
%       v = circshift(v, find(obj.Axis), 2);
%       
%       % Draw
%       h = patch( ...
%           ax ...
%         , 'Faces', f ...
%         , 'Vertices', v ...
%         , 'FaceColor', color('Lochmara') ...
%         , 'EdgeColor', color('Sushi') ...
%       );
%       
%     end
    
  end
  
end
