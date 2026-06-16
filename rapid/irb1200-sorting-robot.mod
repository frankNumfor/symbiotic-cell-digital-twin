MODULE Module1
    CONST robtarget Target_10:=[[522.014083111,0,848.1],[0.5,0,0.866025404,0],[0,-1,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_20:=[[471.917594645,179.647096647,783.81029909],[0.500000003,0.000000021,0.866025402,-0.000000001],[0,-1,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_30:=[[50.012929351,-620.570154958,608.476461025],[0.499999993,0.00000007,0.866025408,0.000000141],[-2,0,-2,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_40:=[[13.757858168,642.232449401,547.164069318],[0.500000124,-0.000000082,0.866025332,-0.000000083],[1,-1,1,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_40_2:=[[13.757858168,642.232449401,745.2553456],[0.500000124,-0.000000082,0.866025332,0.000000083],[1,-1,1,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_20_2:=[[471.917594645,179.647096647,946.241499127],[0.500000003,0.000000021,0.866025402,0.000000001],[0,-1,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_30_2:=[[50.012929351,-620.570154958,861.795938364],[0.499999993,0.00000007,0.866025408,-0.000000141],[-2,0,-2,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    
    
    PROC main()
        VAR num counter := 0; 
        WHILE TRUE DO
            ! Wait until a signal says an object is ready on the conveyor
            WaitUntil in0=1 OR in2=1;
            
            IF in0 = 1 THEN
                assembly;
      
            ELSEIF in2 = 1 THEN
                error1;
                
            ENDIF
 
            ! Wait until the start signal resets before next cycle
            WaitUntil in0=0 AND in2=0;
            
        ENDWHILE
    ENDPROC
    
    PROC assembly()
        
        !move to pick point
        MoveL Target_20,v500,z100,tool0\WObj:=wobj0;
        WaitTime 1;
        
        !close gripper
        SetDO out1,1;
        WaitTime 1;
        
        !move to drop point
        MoveL Target_20_2,v500,z100,tool0\WObj:=wobj0;
        MoveL Target_30_2,v500,z100,tool0\WObj:=wobj0;
        MoveL Target_30,v500,z100,tool0\WObj:=wobj0;
        WaitTime 1;
        
        !open gripper
        SetDO out1,0;
        WaitTime 1;
        
        MoveL Target_10,v500,z100,tool0\WObj:=wobj0;

    ENDPROC

PROC error1()
        
        !move to pick point
        MoveL Target_20,v500,z100,tool0\WObj:=wobj0;
        
        WaitTime 1;
        
        !close gripper
        SetDO out1,1;
        WaitTime 1;
        
        !move to drop point
        MoveL Target_20_2,v500,z100,tool0\WObj:=wobj0;
        MoveL Target_40_2,v500,z100,tool0\WObj:=wobj0;
        MoveL Target_40,v500,z100,tool0\WObj:=wobj0;
        WaitTime 1;
        
        !open gripper
        SetDO out1,0;
        WaitTime 1;
        
        MoveL Target_10,v500,z100,tool0\WObj:=wobj0;    
    ENDPROC

ENDMODULE