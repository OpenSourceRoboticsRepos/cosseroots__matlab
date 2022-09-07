classdef NPendulum < robotics.model.Model
  %% NPENDULUM
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = NPendulum(n, varargin)
      %% NPENDULUM
      
      
      
      % Initialize variables
      bodies = cell(1, n);
      joints = cell(1, n);
      ktr = repmat(ktbranch(), 1, n);
      
      % Principal extent of kinematic chain
      egt = delta(1, 3);
      
      % Build tree
      for in = 1:n
        % Create a body
        bodies{in} = robotics.body.Cuboid(1, 0.90, 0.10, 0.10);
        
        % Parent index
        p = in - 1;
        % Child index, initially empty
        c = [];
        % Every body has children except last body
        if in < n
          c = in + 1;
        end
        
        % Transformation of joint WRT to parent's body
        gt = tformzero();
        
        % Transformation of joint to body
        gb = trans2tform( ...
            0.5 * diag([ bodies{in}.VisualShape.Width , bodies{in}.VisualShape.Depth , bodies{in}.VisualShape.Height ]) * egt ...
        );
        
        % First body?
        if p == 0
          joints{in} = robotics.joint.rigid.Fixed();
          
        % Other bodies
        else
          if rand() > 0.5
            joints{in} = robotics.joint.rigid.RevoluteZ();
            % Transformation of joint to parent's body
            gt = trans2tform( ...
                1.0 * diag([ bodies{p}.VisualShape.Width , bodies{p}.VisualShape.Depth , bodies{p}.VisualShape.Height ]) * egt ...
            );
            
          else
            joints{in} = robotics.joint.rigid.RevoluteY();
            % Transformation of joint to parent's body
            gt = trans2tform( ...
                1.0 * diag([ bodies{p}.VisualShape.Width , bodies{p}.VisualShape.Depth , bodies{p}.VisualShape.Height ]) * egt ...
            );
            
          end
          
        end
        
        % Assign branch structure
        ktr(in) = ktbranch( ...
            'Parent'  , p ...
          , 'Children', c ...
          , 'GTree'   , gt ...
          , 'GBody'   , gb ...
        );
        
      end
      
      % Make object
      obj@robotics.model.Model( ...
          varargin{:} ...
        , 'Body'        , bodies ...
        , 'Joint'       , joints ...
        , 'Tree'        , ktr ...
      );
      
    end
    
  end
  
end
