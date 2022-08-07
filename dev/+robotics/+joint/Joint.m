classdef Joint < robotics.body.Body
  %% JOINT
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Number of generalized position coordinates
    NQ (1, 1) double = 0
    
    % Number of generalized velocities coordinates
    NQdot (1, 1) double = 0
    
    % Number of generalized acceleration coordinates
    NQddot (1, 1) double = 0
    
    % Initial state of joint
    Q0 (1, 1) struct = cosseroots.state.joint()
    
    % Code of joint
    Code (1, :) char = 'Joint'
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Joint(varargin)
      %% JOINT
      
      
      
      % Parse arguments
      args = robotics.joint.Joint.parse( ...
          robotics.joint.Joint.inputParser() ...
        , varargin{:} ....
      );
      
      % Call parents' constructors
      obj@robotics.body.Body();
      
      % Set defaults
      if isempty(args.NQdot)
        args.NQdot = args.NQ;
      end
      if isempty(args.NQddot)
        args.NQddot = args.NQdot;
      end
      
      % Assign object properties
      obj.Code   = args.Code;
      obj.NQ     = args.NQ;
      obj.NQdot  = args.NQdot;
      obj.NQddot = args.NQddot;
      obj.Q0     = args.Q0;
      
    end
    
  end
  
  
  
  %% CONVERSION
  methods
    
    function s = struct(obj)
      %% STRUCT
      
      
      
      s = struct();
      s.Code = obj.Code;
      s.NQ   = obj.NQ;
      
    end
    
  end
  
  
  
  %% STATIC PROTECTED METHODS
  methods ( Static, Access = protected )
    
    function [args, vargs, nargs] = parse(ip, varargin)
      %% PARSE
      
      
      
      narginchk(1, Inf);
      nargoutchk(0, 3);
      
      parse(ip, varargin{:});
      
      args  = ip.Results;
      vargs = ip.Unmatched;
      nargs = numel(fieldnames(args));
      
    end
    
  end
  
  
  
  %% PROTECTED STATIC METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      addParameter(ip, 'Code', 'Joint');
      addParameter(ip, 'NQ', 0);
      addParameter(ip, 'NQdot', []);
      addParameter(ip, 'NQddot', []);
      addParameter(ip, 'Q0', cosseroots.state.joint());
      
      ip.FunctionName    = 'robotics.joint.Joint';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
