classdef NPendulum < robotics.model.Model
  %% NPENDULUM
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = NPendulum(n, varargin)
      %% NPENDULUM
      
      
      
      % Initialize variables
      bodies = cell(1, n);
      joints = cell(1, n);
      ktree = repmat(struct('Parent', [], 'Children', [], 'GTree', []), 1, n);
      
      egt = delta(1, 3);
      
      % Build tree
      for in = 1:n
        bodies{in} = robotics.body.RigidBody.massless('Geometry', geometry.Cuboid(0.90, 0.50, 0.20));
        
        % Parent index
        p = in - 1;
        % Child index, initially empty
        c = [];
        % Every body has children except last body
        if in < n
          c = in + 1;
        end
        
        % Transformation of body WRT to joint
        gt = tformunit();
        
        % First body
        if p == 0
          joints{in} = robotics.joint.rigid.Free();
%           gt = trans2tform( ...
%               0.5 * diag([ bodies{in}.Geometry.Width , bodies{in}.Geometry.Depth , bodies{in}.Geometry.Height ]) * egt ...
%           );
          
        % Other bodies
        else
          joints{in} = robotics.joint.rigid.RevoluteY();
%           gt = trans2tform( ...
%               1.0 * diag([ bodies{p}.Geometry.Width , bodies{p}.Geometry.Depth , bodies{p}.Geometry.Height ]) * egt ...
%           );
          
        end
        
        % Assign branch structure
        ktree(in) = struct( ...
            'Parent', p ...
          , 'Children', c ...
          , 'GTree', gt ...
        );
        
      end
      
      % Make object
      obj@robotics.model.Model( ...
          varargin{:} ...
        , 'Body'        , bodies ...
        , 'Joint'       , joints ...
        , 'Tree'        , ktree ...
      );
      
    end
    
  end
  
end
