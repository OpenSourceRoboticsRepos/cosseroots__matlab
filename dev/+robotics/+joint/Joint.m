classdef Joint < robotics.body.Body
  %% JOINT
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Number of generalized coordinates
    NQ (1, 1) double = 0
    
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
      
      % Assign object properties
      obj.Code = args.Code;
      obj.NQ   = args.NQ;
      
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
      
      addParameter(ip, 'NQ', 0);
      addParameter(ip, 'Code', 'Joint');
      
      ip.FunctionName    = 'robotics.joint.Joint';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
