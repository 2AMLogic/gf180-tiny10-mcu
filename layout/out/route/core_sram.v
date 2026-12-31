module core_sram (clk,
    io_addr_0,
    io_addr_1,
    io_addr_2,
    io_addr_3,
    io_addr_4,
    io_addr_5,
    io_read,
    io_wdata_0,
    io_wdata_1,
    io_wdata_2,
    io_wdata_3,
    io_wdata_4,
    io_wdata_5,
    io_wdata_6,
    io_wdata_7,
    io_wmask_0,
    io_wmask_1,
    io_wmask_2,
    io_wmask_3,
    io_wmask_4,
    io_wmask_5,
    io_wmask_6,
    io_wmask_7,
    irq_ack_1,
    irq_ack_10,
    irq_ack_2,
    irq_ack_3,
    irq_ack_4,
    irq_ack_5,
    irq_ack_6,
    irq_ack_7,
    irq_ack_8,
    irq_ack_9,
    rst_n,
    trace_pc_0,
    trace_pc_1,
    trace_pc_2,
    trace_pc_3,
    trace_pc_4,
    trace_pc_5,
    trace_pc_6,
    trace_pc_7,
    trace_pc_8,
    trace_valid,
    io_rdata,
    irq);
 input clk;
 output io_addr_0;
 output io_addr_1;
 output io_addr_2;
 output io_addr_3;
 output io_addr_4;
 output io_addr_5;
 output io_read;
 output io_wdata_0;
 output io_wdata_1;
 output io_wdata_2;
 output io_wdata_3;
 output io_wdata_4;
 output io_wdata_5;
 output io_wdata_6;
 output io_wdata_7;
 output io_wmask_0;
 output io_wmask_1;
 output io_wmask_2;
 output io_wmask_3;
 output io_wmask_4;
 output io_wmask_5;
 output io_wmask_6;
 output io_wmask_7;
 output irq_ack_1;
 output irq_ack_10;
 output irq_ack_2;
 output irq_ack_3;
 output irq_ack_4;
 output irq_ack_5;
 output irq_ack_6;
 output irq_ack_7;
 output irq_ack_8;
 output irq_ack_9;
 input rst_n;
 output trace_pc_0;
 output trace_pc_1;
 output trace_pc_2;
 output trace_pc_3;
 output trace_pc_4;
 output trace_pc_5;
 output trace_pc_6;
 output trace_pc_7;
 output trace_pc_8;
 output trace_valid;
 input [7:0] io_rdata;
 input [10:1] irq;

 wire _000_;
 wire _001_;
 wire _002_;
 wire _003_;
 wire _004_;
 wire _005_;
 wire _006_;
 wire _007_;
 wire _008_;
 wire _009_;
 wire _010_;
 wire _011_;
 wire _012_;
 wire _013_;
 wire _014_;
 wire _015_;
 wire _016_;
 wire _017_;
 wire _018_;
 wire _019_;
 wire _020_;
 wire _021_;
 wire _022_;
 wire _023_;
 wire _024_;
 wire _025_;
 wire _026_;
 wire _027_;
 wire _028_;
 wire _029_;
 wire _030_;
 wire _031_;
 wire _032_;
 wire _033_;
 wire _034_;
 wire _035_;
 wire _036_;
 wire _037_;
 wire _038_;
 wire _039_;
 wire _040_;
 wire _041_;
 wire _042_;
 wire _043_;
 wire _044_;
 wire _045_;
 wire _046_;
 wire _047_;
 wire _048_;
 wire _049_;
 wire _050_;
 wire _051_;
 wire _052_;
 wire _053_;
 wire _054_;
 wire _055_;
 wire _056_;
 wire _057_;
 wire _058_;
 wire _059_;
 wire _060_;
 wire _061_;
 wire _062_;
 wire _063_;
 wire _064_;
 wire _065_;
 wire _066_;
 wire _067_;
 wire _068_;
 wire _069_;
 wire _070_;
 wire _071_;
 wire _072_;
 wire _073_;
 wire cen;
 wire net45;
 wire net58;
 wire net59;
 wire io_addr_4152;
 wire net61;
 wire \u_core/_000_ ;
 wire \u_core/_001_ ;
 wire \u_core/_002_ ;
 wire \u_core/_003_ ;
 wire \u_core/_004_ ;
 wire \u_core/_005_ ;
 wire \u_core/_006_ ;
 wire \u_core/_007_ ;
 wire \u_core/_008_ ;
 wire \u_core/_009_ ;
 wire \u_core/_010_ ;
 wire \u_core/_011_ ;
 wire \u_core/_012_ ;
 wire \u_core/_013_ ;
 wire \u_core/_014_ ;
 wire \u_core/_015_ ;
 wire \u_core/_016_ ;
 wire \u_core/_017_ ;
 wire \u_core/_018_ ;
 wire \u_core/_019_ ;
 wire \u_core/_020_ ;
 wire \u_core/_021_ ;
 wire \u_core/_022_ ;
 wire \u_core/_023_ ;
 wire \u_core/_024_ ;
 wire \u_core/_025_ ;
 wire \u_core/_026_ ;
 wire \u_core/_027_ ;
 wire \u_core/_028_ ;
 wire \u_core/_029_ ;
 wire \u_core/u_data/u_ram/net106 ;
 wire \u_core/_031_ ;
 wire \u_core/_032_ ;
 wire \u_core/_033_ ;
 wire \u_core/_034_ ;
 wire \u_core/_035_ ;
 wire \u_core/_036_ ;
 wire \u_core/_037_ ;
 wire \u_core/_038_ ;
 wire \u_core/_039_ ;
 wire \u_core/_040_ ;
 wire \u_core/_041_ ;
 wire \u_core/_042_ ;
 wire \u_core/_043_ ;
 wire \u_core/_044_ ;
 wire \u_core/_045_ ;
 wire \u_core/_046_ ;
 wire \u_core/_047_ ;
 wire \u_core/_048_ ;
 wire \u_core/_049_ ;
 wire \u_core/_050_ ;
 wire \u_core/_051_ ;
 wire \u_core/_052_ ;
 wire \u_core/_053_ ;
 wire \u_core/_054_ ;
 wire \u_core/_055_ ;
 wire \u_core/_056_ ;
 wire \u_core/alu_known ;
 wire \u_core/alu_write ;
 wire \u_core/byte_nvm ;
 wire \u_core/byte_req ;
 wire \u_core/byte_valid ;
 wire \u_core/data_done ;
 wire \u_core/data_hold ;
 wire \u_core/execute ;
 wire \u_core/flow_done ;
 wire \u_core/flow_hold ;
 wire \u_core/i_clear ;
 wire \u_core/i_set ;
 wire \u_core/instr_valid ;
 wire \u_core/jump ;
 wire \u_core/load ;
 wire \u_core/pointer_write ;
 wire \u_core/pull ;
 wire \u_core/push ;
 wire \u_core/sleep ;
 wire \u_core/sp_up ;
 wire \u_core/sreg_write ;
 wire \u_core/wdr ;
 wire \u_core/u_alu/_000_ ;
 wire \u_core/u_alu/_001_ ;
 wire \u_core/u_alu/_002_ ;
 wire \u_core/u_alu/_003_ ;
 wire \u_core/u_alu/_004_ ;
 wire \u_core/u_alu/_005_ ;
 wire \u_core/u_alu/_006_ ;
 wire \u_core/u_alu/_007_ ;
 wire \u_core/u_alu/_008_ ;
 wire \u_core/u_alu/_009_ ;
 wire \u_core/u_alu/_010_ ;
 wire \u_core/u_alu/_011_ ;
 wire \u_core/u_alu/_012_ ;
 wire \u_core/u_alu/_013_ ;
 wire \u_core/u_alu/_014_ ;
 wire \u_core/u_alu/_015_ ;
 wire \u_core/u_alu/_016_ ;
 wire \u_core/u_alu/_017_ ;
 wire \u_core/u_alu/_018_ ;
 wire \u_core/u_alu/_019_ ;
 wire \u_core/u_alu/_020_ ;
 wire \u_core/u_alu/_021_ ;
 wire \u_core/u_alu/_022_ ;
 wire \u_core/u_alu/_023_ ;
 wire \u_core/u_alu/_024_ ;
 wire \u_core/u_alu/_025_ ;
 wire \u_core/u_alu/_026_ ;
 wire \u_core/u_alu/_027_ ;
 wire \u_core/u_alu/_028_ ;
 wire \u_core/u_alu/_029_ ;
 wire \u_core/u_alu/_030_ ;
 wire \u_core/u_alu/_031_ ;
 wire \u_core/u_alu/_032_ ;
 wire \u_core/u_alu/_033_ ;
 wire \u_core/net185 ;
 wire \u_core/u_alu/_035_ ;
 wire \u_core/u_alu/_036_ ;
 wire \u_core/u_alu/_037_ ;
 wire \u_core/u_alu/_038_ ;
 wire \u_core/u_alu/_039_ ;
 wire \u_core/u_alu/_040_ ;
 wire \u_core/u_alu/_041_ ;
 wire \u_core/u_alu/_042_ ;
 wire \u_core/u_alu/_043_ ;
 wire \u_core/u_alu/_044_ ;
 wire \u_core/u_alu/_045_ ;
 wire \u_core/u_alu/_046_ ;
 wire \u_core/u_alu/_047_ ;
 wire \u_core/u_alu/_048_ ;
 wire \u_core/u_alu/_049_ ;
 wire \u_core/u_alu/_050_ ;
 wire \u_core/u_alu/_051_ ;
 wire \u_core/u_alu/_052_ ;
 wire \u_core/u_alu/_053_ ;
 wire \u_core/u_alu/_054_ ;
 wire \u_core/u_alu/_055_ ;
 wire \u_core/u_alu/_056_ ;
 wire \u_core/u_alu/_057_ ;
 wire \u_core/u_alu/_058_ ;
 wire \u_core/u_alu/_059_ ;
 wire \u_core/u_alu/_060_ ;
 wire \u_core/u_alu/_061_ ;
 wire \u_core/u_alu/_062_ ;
 wire \u_core/u_alu/_063_ ;
 wire \u_core/u_alu/_064_ ;
 wire clknet_leaf_24_clk_regs;
 wire \u_core/u_alu/_066_ ;
 wire \u_core/u_alu/_067_ ;
 wire \u_core/u_alu/_068_ ;
 wire \u_core/u_alu/_069_ ;
 wire \u_core/u_alu/_070_ ;
 wire \u_core/u_alu/_071_ ;
 wire \u_core/u_alu/_072_ ;
 wire \u_core/u_alu/_073_ ;
 wire \u_core/u_alu/_074_ ;
 wire \u_core/u_alu/_075_ ;
 wire clknet_leaf_25_clk_regs;
 wire \u_core/u_alu/_077_ ;
 wire \u_core/u_alu/_078_ ;
 wire clknet_leaf_17_clk_regs;
 wire \u_core/u_alu/_080_ ;
 wire \u_core/u_alu/_081_ ;
 wire \u_core/u_alu/_082_ ;
 wire \u_core/u_alu/_083_ ;
 wire \u_core/u_alu/_084_ ;
 wire \u_core/u_alu/_085_ ;
 wire \u_core/u_alu/_086_ ;
 wire \u_core/u_alu/_087_ ;
 wire \u_core/u_alu/_088_ ;
 wire \u_core/u_alu/_089_ ;
 wire \u_core/u_alu/_090_ ;
 wire \u_core/u_alu/_091_ ;
 wire \u_core/u_alu/_092_ ;
 wire \u_core/u_alu/_093_ ;
 wire \u_core/u_alu/_094_ ;
 wire \u_core/u_alu/_095_ ;
 wire \u_core/u_alu/_096_ ;
 wire \u_core/u_alu/_097_ ;
 wire \u_core/u_alu/_098_ ;
 wire \u_core/u_alu/_099_ ;
 wire \u_core/u_alu/_100_ ;
 wire \u_core/u_alu/_101_ ;
 wire \u_core/u_alu/_102_ ;
 wire \u_core/u_alu/_103_ ;
 wire \u_core/u_alu/_104_ ;
 wire \u_core/u_alu/_105_ ;
 wire \u_core/u_alu/_106_ ;
 wire \u_core/u_alu/_107_ ;
 wire \u_core/u_alu/_108_ ;
 wire \u_core/u_alu/_109_ ;
 wire \u_core/u_alu/_110_ ;
 wire \u_core/u_alu/_111_ ;
 wire \u_core/u_alu/_112_ ;
 wire \u_core/u_alu/_113_ ;
 wire \u_core/u_alu/_114_ ;
 wire \u_core/u_alu/_115_ ;
 wire \u_core/u_alu/_116_ ;
 wire \u_core/u_alu/_117_ ;
 wire \u_core/u_alu/_118_ ;
 wire clknet_leaf_18_clk_regs;
 wire \u_core/u_alu/_120_ ;
 wire \u_core/u_alu/_121_ ;
 wire \u_core/u_alu/_122_ ;
 wire \u_core/u_alu/_123_ ;
 wire \u_core/u_alu/_124_ ;
 wire \u_core/u_alu/_125_ ;
 wire \u_core/u_alu/_126_ ;
 wire \u_core/u_alu/_127_ ;
 wire \u_core/u_alu/_128_ ;
 wire \u_core/u_alu/_129_ ;
 wire \u_core/u_alu/_130_ ;
 wire \u_core/u_alu/_131_ ;
 wire \u_core/u_alu/_132_ ;
 wire \u_core/u_control/net175 ;
 wire \u_core/u_alu/_134_ ;
 wire \u_core/u_alu/_135_ ;
 wire \u_core/u_alu/_136_ ;
 wire \u_core/u_alu/_137_ ;
 wire \u_core/u_alu/_138_ ;
 wire \u_core/u_alu/_139_ ;
 wire \u_core/u_alu/_140_ ;
 wire \u_core/u_alu/_141_ ;
 wire \u_core/u_alu/_142_ ;
 wire \u_core/u_alu/_143_ ;
 wire \u_core/u_alu/_144_ ;
 wire \u_core/u_alu/_145_ ;
 wire \u_core/u_alu/_146_ ;
 wire \u_core/u_alu/_147_ ;
 wire \u_core/u_alu/_148_ ;
 wire \u_core/u_alu/_149_ ;
 wire \u_core/u_alu/_150_ ;
 wire \u_core/u_alu/_151_ ;
 wire \u_core/u_alu/_152_ ;
 wire \u_core/u_alu/_153_ ;
 wire \u_core/u_alu/_154_ ;
 wire \u_core/u_alu/_155_ ;
 wire \u_core/u_alu/_156_ ;
 wire \u_core/u_alu/_157_ ;
 wire \u_core/u_alu/_158_ ;
 wire \u_core/u_alu/_159_ ;
 wire \u_core/u_alu/_160_ ;
 wire \u_core/u_alu/_161_ ;
 wire \u_core/u_alu/_162_ ;
 wire \u_core/u_alu/_163_ ;
 wire \u_core/u_alu/_164_ ;
 wire \u_core/u_alu/_165_ ;
 wire \u_core/u_alu/_166_ ;
 wire \u_core/u_alu/_167_ ;
 wire \u_core/u_alu/_168_ ;
 wire \u_core/u_alu/_169_ ;
 wire \u_core/u_alu/_170_ ;
 wire \u_core/u_alu/_171_ ;
 wire \u_core/u_alu/_172_ ;
 wire \u_core/u_alu/_173_ ;
 wire \u_core/u_alu/_174_ ;
 wire \u_core/u_alu/_175_ ;
 wire \u_core/u_alu/_176_ ;
 wire \u_core/u_alu/_177_ ;
 wire \u_core/u_alu/_178_ ;
 wire \u_core/u_alu/_179_ ;
 wire \u_core/u_alu/_180_ ;
 wire \u_core/u_alu/_181_ ;
 wire \u_core/u_alu/_182_ ;
 wire \u_core/u_alu/_183_ ;
 wire \u_core/u_alu/_184_ ;
 wire \u_core/u_alu/_185_ ;
 wire \u_core/u_alu/_186_ ;
 wire \u_core/u_alu/_187_ ;
 wire \u_core/u_alu/_188_ ;
 wire \u_core/u_alu/_189_ ;
 wire \u_core/u_alu/_190_ ;
 wire \u_core/u_alu/_191_ ;
 wire \u_core/u_alu/_192_ ;
 wire \u_core/u_alu/_193_ ;
 wire \u_core/u_alu/_194_ ;
 wire \u_core/u_alu/_195_ ;
 wire \u_core/u_alu/_196_ ;
 wire \u_core/u_alu/_197_ ;
 wire \u_core/u_alu/_198_ ;
 wire \u_core/u_alu/_199_ ;
 wire \u_core/u_alu/_200_ ;
 wire \u_core/u_alu/_201_ ;
 wire \u_core/u_alu/_202_ ;
 wire \u_core/u_alu/_203_ ;
 wire \u_core/u_alu/_204_ ;
 wire \u_core/u_alu/_205_ ;
 wire \u_core/u_alu/_206_ ;
 wire \u_core/u_alu/_207_ ;
 wire \u_core/u_alu/_208_ ;
 wire \u_core/u_alu/_209_ ;
 wire \u_core/u_alu/_210_ ;
 wire \u_core/u_alu/_211_ ;
 wire \u_core/u_alu/_212_ ;
 wire \u_core/u_alu/_213_ ;
 wire \u_core/u_alu/_214_ ;
 wire \u_core/u_alu/_215_ ;
 wire \u_core/u_alu/_216_ ;
 wire \u_core/u_alu/_217_ ;
 wire \u_core/u_alu/_218_ ;
 wire \u_core/u_alu/_219_ ;
 wire \u_core/u_alu/_220_ ;
 wire \u_core/u_alu/_221_ ;
 wire \u_core/u_alu/_222_ ;
 wire \u_core/u_alu/_223_ ;
 wire \u_core/u_alu/_224_ ;
 wire \u_core/u_alu/_225_ ;
 wire \u_core/u_alu/_226_ ;
 wire \u_core/u_alu/_227_ ;
 wire \u_core/u_alu/_228_ ;
 wire \u_core/u_alu/_229_ ;
 wire \u_core/u_alu/_230_ ;
 wire \u_core/u_alu/_231_ ;
 wire \u_core/u_alu/_232_ ;
 wire \u_core/u_alu/_233_ ;
 wire \u_core/u_alu/_234_ ;
 wire \u_core/u_alu/_235_ ;
 wire \u_core/u_alu/_236_ ;
 wire \u_core/u_alu/_237_ ;
 wire \u_core/u_alu/_238_ ;
 wire \u_core/u_alu/_239_ ;
 wire \u_core/u_alu/_240_ ;
 wire \u_core/u_alu/_241_ ;
 wire \u_core/u_alu/_242_ ;
 wire \u_core/u_alu/_243_ ;
 wire \u_core/u_alu/_244_ ;
 wire \u_core/u_alu/_245_ ;
 wire \u_core/u_alu/_246_ ;
 wire \u_core/u_alu/_247_ ;
 wire \u_core/u_alu/_248_ ;
 wire \u_core/u_alu/_249_ ;
 wire \u_core/u_alu/_250_ ;
 wire \u_core/u_alu/_251_ ;
 wire \u_core/u_alu/_252_ ;
 wire \u_core/u_alu/_253_ ;
 wire \u_core/u_alu/_254_ ;
 wire \u_core/u_alu/_255_ ;
 wire \u_core/u_alu/_256_ ;
 wire \u_core/u_alu/_257_ ;
 wire \u_core/u_alu/_258_ ;
 wire \u_core/u_alu/_259_ ;
 wire \u_core/u_alu/_260_ ;
 wire \u_core/u_alu/_261_ ;
 wire clknet_leaf_16_clk_regs;
 wire \u_core/u_alu/cout ;
 wire \u_core/u_alu/u_add/_00_ ;
 wire \u_core/u_alu/u_add/_01_ ;
 wire \u_core/u_alu/u_add/_02_ ;
 wire \u_core/u_alu/u_add/_03_ ;
 wire \u_core/u_alu/u_add/_04_ ;
 wire \u_core/u_alu/u_add/_05_ ;
 wire \u_core/u_alu/u_add/_06_ ;
 wire \u_core/u_alu/u_add/_07_ ;
 wire \u_core/u_alu/u_add/_08_ ;
 wire \u_core/u_alu/u_add/_09_ ;
 wire \u_core/u_alu/u_add/_10_ ;
 wire \u_core/u_alu/u_add/_11_ ;
 wire \u_core/u_alu/u_add/_12_ ;
 wire \u_core/u_alu/u_add/_13_ ;
 wire \u_core/u_alu/u_add/_14_ ;
 wire \u_core/u_alu/u_add/_15_ ;
 wire \u_core/u_alu/u_add/_16_ ;
 wire \u_core/u_alu/u_add/_17_ ;
 wire \u_core/u_alu/u_add/_18_ ;
 wire \u_core/u_alu/u_add/_19_ ;
 wire \u_core/u_alu/u_add/_20_ ;
 wire \u_core/u_alu/u_add/_21_ ;
 wire \u_core/u_alu/u_add/_22_ ;
 wire \u_core/u_alu/u_add/_23_ ;
 wire \u_core/u_control/_000_ ;
 wire \u_core/u_control/_001_ ;
 wire \u_core/u_control/_002_ ;
 wire \u_core/u_control/_003_ ;
 wire \u_core/u_control/_004_ ;
 wire \u_core/u_control/_005_ ;
 wire \u_core/u_control/_006_ ;
 wire \u_core/u_control/_007_ ;
 wire \u_core/u_control/_008_ ;
 wire \u_core/u_control/_009_ ;
 wire \u_core/u_control/_010_ ;
 wire \u_core/u_control/_011_ ;
 wire \u_core/u_control/_012_ ;
 wire \u_core/u_control/_013_ ;
 wire \u_core/u_control/_014_ ;
 wire \u_core/u_control/_015_ ;
 wire \u_core/u_control/_016_ ;
 wire \u_core/u_control/_017_ ;
 wire \u_core/u_control/_018_ ;
 wire \u_core/u_control/_019_ ;
 wire \u_core/u_control/_020_ ;
 wire \u_core/u_control/_021_ ;
 wire \u_core/u_control/_022_ ;
 wire \u_core/u_control/_023_ ;
 wire \u_core/u_control/_024_ ;
 wire \u_core/u_control/_025_ ;
 wire \u_core/u_control/_026_ ;
 wire \u_core/u_control/_027_ ;
 wire \u_core/u_control/_028_ ;
 wire \u_core/u_control/_029_ ;
 wire \u_core/u_control/_030_ ;
 wire \u_core/u_control/_031_ ;
 wire \u_core/u_control/_032_ ;
 wire clknet_leaf_19_clk_regs;
 wire \u_core/u_control/_034_ ;
 wire \u_core/u_control/_035_ ;
 wire \u_core/u_control/_036_ ;
 wire \u_core/u_control/_037_ ;
 wire clknet_leaf_20_clk_regs;
 wire \u_core/u_control/_039_ ;
 wire \u_core/u_control/_040_ ;
 wire \u_core/u_control/_041_ ;
 wire \u_core/u_control/_042_ ;
 wire \u_core/u_control/_043_ ;
 wire \u_core/u_control/_044_ ;
 wire \u_core/u_control/_045_ ;
 wire \u_core/u_control/_046_ ;
 wire \u_core/u_control/_047_ ;
 wire \u_core/u_control/_048_ ;
 wire \u_core/u_control/_049_ ;
 wire \u_core/u_control/_050_ ;
 wire \u_core/u_control/_051_ ;
 wire clknet_leaf_26_clk_regs;
 wire \u_core/u_control/_053_ ;
 wire \u_core/u_control/_054_ ;
 wire \u_core/u_control/_055_ ;
 wire \u_core/u_control/_056_ ;
 wire \u_core/u_control/_057_ ;
 wire \u_core/u_control/_058_ ;
 wire \u_core/u_control/_059_ ;
 wire \u_core/u_control/_060_ ;
 wire \u_core/u_control/_061_ ;
 wire \u_core/u_control/_062_ ;
 wire \u_core/u_control/_063_ ;
 wire \u_core/u_control/_064_ ;
 wire \u_core/u_control/_065_ ;
 wire \u_core/u_control/_066_ ;
 wire \u_core/u_control/_067_ ;
 wire \u_core/u_regs/net181 ;
 wire \u_core/u_control/_069_ ;
 wire \u_core/u_control/_070_ ;
 wire \u_core/u_control/_071_ ;
 wire \u_core/u_control/_072_ ;
 wire \u_core/u_control/_073_ ;
 wire \u_core/u_control/_074_ ;
 wire \u_core/u_control/_075_ ;
 wire \u_core/u_control/_076_ ;
 wire \u_core/u_control/_077_ ;
 wire \u_core/u_control/_078_ ;
 wire \u_core/u_control/_079_ ;
 wire \u_core/u_control/_080_ ;
 wire \u_core/u_control/_081_ ;
 wire \u_core/u_control/_082_ ;
 wire \u_core/u_control/_083_ ;
 wire clknet_leaf_21_clk_regs;
 wire \u_core/u_control/_085_ ;
 wire \u_core/u_control/_086_ ;
 wire \u_core/u_control/_087_ ;
 wire \u_core/u_control/_088_ ;
 wire \u_core/u_control/_089_ ;
 wire \u_core/u_control/_090_ ;
 wire \u_core/u_control/_091_ ;
 wire \u_core/u_control/_092_ ;
 wire \u_core/u_control/_093_ ;
 wire \u_core/u_control/_094_ ;
 wire \u_core/u_control/_095_ ;
 wire \u_core/u_control/_096_ ;
 wire \u_core/u_control/_097_ ;
 wire \u_core/u_control/_098_ ;
 wire \u_core/u_control/_099_ ;
 wire \u_core/u_control/_100_ ;
 wire \u_core/u_control/_101_ ;
 wire \u_core/u_control/_102_ ;
 wire \u_core/u_control/_103_ ;
 wire \u_core/u_control/_104_ ;
 wire \u_core/u_control/_105_ ;
 wire \u_core/u_control/_106_ ;
 wire clknet_leaf_12_clk_regs;
 wire \u_core/u_control/_108_ ;
 wire \u_core/u_control/_109_ ;
 wire \u_core/u_control/_110_ ;
 wire \u_core/u_control/_111_ ;
 wire \u_core/u_control/_112_ ;
 wire \u_core/u_control/_113_ ;
 wire \u_core/u_control/_114_ ;
 wire \u_core/u_control/_115_ ;
 wire \u_core/u_control/_116_ ;
 wire \u_core/u_control/_117_ ;
 wire \u_core/u_control/_118_ ;
 wire \u_core/u_control/_119_ ;
 wire \u_core/u_control/_120_ ;
 wire \u_core/u_control/_121_ ;
 wire \u_core/u_control/_122_ ;
 wire \u_core/u_control/_123_ ;
 wire \u_core/u_control/_124_ ;
 wire \u_core/u_control/_125_ ;
 wire \u_core/u_control/_126_ ;
 wire \u_core/u_control/_127_ ;
 wire \u_core/u_control/_128_ ;
 wire \u_core/u_control/_129_ ;
 wire \u_core/u_control/_130_ ;
 wire \u_core/u_control/_131_ ;
 wire \u_core/u_control/_132_ ;
 wire \u_core/u_control/_133_ ;
 wire \u_core/u_control/_134_ ;
 wire \u_core/u_control/_135_ ;
 wire \u_core/u_control/_136_ ;
 wire \u_core/u_control/_137_ ;
 wire \u_core/u_control/_138_ ;
 wire \u_core/u_control/_139_ ;
 wire \u_core/u_control/_140_ ;
 wire \u_core/u_control/_141_ ;
 wire \u_core/u_control/_142_ ;
 wire \u_core/u_control/_143_ ;
 wire \u_core/u_control/_144_ ;
 wire \u_core/u_control/_145_ ;
 wire \u_core/u_control/_146_ ;
 wire \u_core/u_control/_147_ ;
 wire \u_core/u_control/_148_ ;
 wire \u_core/u_control/_149_ ;
 wire \u_core/u_control/_150_ ;
 wire \u_core/u_control/_151_ ;
 wire \u_core/u_control/_152_ ;
 wire \u_core/u_control/_153_ ;
 wire \u_core/u_control/_154_ ;
 wire \u_core/u_control/_155_ ;
 wire \u_core/u_control/_156_ ;
 wire \u_core/u_control/_157_ ;
 wire \u_core/u_control/_158_ ;
 wire \u_core/u_control/_159_ ;
 wire \u_core/u_control/_160_ ;
 wire \u_core/u_control/_161_ ;
 wire \u_core/u_control/_162_ ;
 wire \u_core/u_control/_163_ ;
 wire \u_core/u_control/_164_ ;
 wire \u_core/u_control/_165_ ;
 wire \u_core/u_control/_166_ ;
 wire \u_core/u_control/_167_ ;
 wire \u_core/u_control/_168_ ;
 wire \u_core/u_control/_169_ ;
 wire \u_core/u_control/_170_ ;
 wire \u_core/u_control/_171_ ;
 wire \u_core/u_control/_172_ ;
 wire \u_core/u_control/_173_ ;
 wire \u_core/u_control/_174_ ;
 wire \u_core/u_control/_175_ ;
 wire \u_core/u_control/_176_ ;
 wire \u_core/u_control/_177_ ;
 wire \u_core/u_control/_178_ ;
 wire \u_core/u_control/_179_ ;
 wire \u_core/u_control/_180_ ;
 wire \u_core/u_control/_181_ ;
 wire \u_core/u_control/_182_ ;
 wire \u_core/u_control/_183_ ;
 wire \u_core/u_control/_184_ ;
 wire \u_core/u_control/_185_ ;
 wire \u_core/u_control/_186_ ;
 wire \u_core/u_control/_187_ ;
 wire \u_core/u_control/_188_ ;
 wire \u_core/u_control/_189_ ;
 wire \u_core/u_control/_190_ ;
 wire \u_core/u_control/_191_ ;
 wire \u_core/u_control/_192_ ;
 wire \u_core/u_control/_193_ ;
 wire \u_core/u_control/_194_ ;
 wire \u_core/u_control/_195_ ;
 wire \u_core/u_control/_196_ ;
 wire \u_core/u_control/_197_ ;
 wire \u_core/u_control/_198_ ;
 wire \u_core/u_control/_199_ ;
 wire \u_core/u_control/_200_ ;
 wire \u_core/u_control/_201_ ;
 wire \u_core/u_control/_202_ ;
 wire \u_core/u_control/_203_ ;
 wire \u_core/u_control/_204_ ;
 wire \u_core/u_control/_205_ ;
 wire \u_core/u_control/_206_ ;
 wire \u_core/u_control/_207_ ;
 wire \u_core/u_control/_208_ ;
 wire \u_core/u_control/_209_ ;
 wire \u_core/u_control/_210_ ;
 wire \u_core/u_control/_211_ ;
 wire \u_core/u_control/_212_ ;
 wire \u_core/u_control/_213_ ;
 wire \u_core/u_control/_214_ ;
 wire \u_core/u_control/_215_ ;
 wire \u_core/u_control/_216_ ;
 wire \u_core/u_control/_217_ ;
 wire \u_core/u_control/_218_ ;
 wire \u_core/u_control/_219_ ;
 wire \u_core/u_control/_220_ ;
 wire \u_core/u_control/_221_ ;
 wire \u_core/u_control/_222_ ;
 wire \u_core/u_control/_223_ ;
 wire \u_core/u_control/_224_ ;
 wire \u_core/u_control/_225_ ;
 wire \u_core/u_control/_226_ ;
 wire \u_core/u_control/_227_ ;
 wire \u_core/u_control/_228_ ;
 wire \u_core/u_control/_229_ ;
 wire \u_core/u_control/entering ;
 wire \u_core/u_control/jumped ;
 wire \u_core/u_control/one_more ;
 wire \u_core/u_control/pc8 ;
 wire \u_core/u_control/u_target/_00_ ;
 wire \u_core/u_control/u_target/_01_ ;
 wire \u_core/u_control/u_target/_02_ ;
 wire \u_core/u_control/u_target/_03_ ;
 wire \u_core/u_control/u_target/_04_ ;
 wire \u_core/u_control/u_target/_05_ ;
 wire \u_core/u_control/u_target/_06_ ;
 wire \u_core/u_control/u_target/_07_ ;
 wire \u_core/u_control/u_target/_08_ ;
 wire \u_core/u_control/u_target/_09_ ;
 wire \u_core/u_control/u_target/_10_ ;
 wire \u_core/u_control/u_target/_11_ ;
 wire \u_core/u_control/u_target/_12_ ;
 wire \u_core/u_control/u_target/_13_ ;
 wire \u_core/u_control/u_target/_14_ ;
 wire \u_core/u_control/u_target/_15_ ;
 wire \u_core/u_control/u_target/_16_ ;
 wire \u_core/u_control/u_target/_17_ ;
 wire \u_core/u_control/u_target/_18_ ;
 wire \u_core/u_control/u_target/_19_ ;
 wire \u_core/u_control/u_target/_20_ ;
 wire \u_core/u_control/u_target/_21_ ;
 wire \u_core/u_control/u_target/_22_ ;
 wire \u_core/u_control/u_target/_23_ ;
 wire \u_core/u_control/u_target/_24_ ;
 wire \u_core/u_control/u_target/_25_ ;
 wire \u_core/u_control/u_target/_26_ ;
 wire \u_core/u_control/u_target/_27_ ;
 wire \u_core/u_control/u_target/_28_ ;
 wire \u_core/u_control/u_target/_29_ ;
 wire \u_core/u_control/u_target/cout ;
 wire \u_core/u_data/_000_ ;
 wire \u_core/u_data/_001_ ;
 wire \u_core/u_data/_002_ ;
 wire \u_core/u_data/_003_ ;
 wire \u_core/u_data/_004_ ;
 wire \u_core/u_data/_005_ ;
 wire \u_core/u_data/_006_ ;
 wire \u_core/u_data/_007_ ;
 wire \u_core/u_data/_008_ ;
 wire \u_core/u_data/_009_ ;
 wire \u_core/u_data/_010_ ;
 wire \u_core/u_data/_011_ ;
 wire \u_core/u_data/_012_ ;
 wire \u_core/u_data/_013_ ;
 wire \u_core/u_data/_014_ ;
 wire \u_core/u_data/_015_ ;
 wire \u_core/u_data/_016_ ;
 wire \u_core/u_data/_017_ ;
 wire \u_core/u_data/_018_ ;
 wire \u_core/u_data/_019_ ;
 wire \u_core/u_data/_020_ ;
 wire \u_core/u_data/_021_ ;
 wire \u_core/u_data/_022_ ;
 wire \u_core/u_data/_023_ ;
 wire \u_core/u_data/_024_ ;
 wire \u_core/u_data/_025_ ;
 wire \u_core/u_data/_026_ ;
 wire \u_core/u_data/_027_ ;
 wire \u_core/u_data/_028_ ;
 wire \u_core/u_data/_029_ ;
 wire \u_core/u_data/_030_ ;
 wire \u_core/u_data/_031_ ;
 wire \u_core/u_data/_032_ ;
 wire \u_core/u_data/_033_ ;
 wire \u_core/u_data/_034_ ;
 wire \u_core/u_data/_035_ ;
 wire \u_core/u_data/_036_ ;
 wire \u_core/u_data/_037_ ;
 wire \u_core/u_data/_038_ ;
 wire \u_core/u_data/_039_ ;
 wire \u_core/u_data/_040_ ;
 wire \u_core/u_control/net176 ;
 wire \u_core/net174 ;
 wire \u_core/u_data/_043_ ;
 wire \u_core/u_data/_044_ ;
 wire \u_core/u_data/_045_ ;
 wire \u_core/u_data/_046_ ;
 wire \u_core/u_data/_047_ ;
 wire \u_core/u_data/_048_ ;
 wire \u_core/u_data/_049_ ;
 wire \u_core/u_data/_050_ ;
 wire \u_core/u_data/_051_ ;
 wire \u_core/u_data/_052_ ;
 wire \u_core/u_data/_053_ ;
 wire \u_core/u_data/_054_ ;
 wire \u_core/u_data/_055_ ;
 wire \u_core/u_data/_056_ ;
 wire \u_core/u_data/net179 ;
 wire \u_core/u_data/_058_ ;
 wire \u_core/u_data/net173 ;
 wire \u_core/u_data/_060_ ;
 wire net189;
 wire \u_core/u_data/_062_ ;
 wire \u_core/u_data/_063_ ;
 wire \u_core/net180 ;
 wire \u_core/u_data/_065_ ;
 wire \u_core/u_data/_066_ ;
 wire \u_core/u_data/_067_ ;
 wire \u_core/u_data/_068_ ;
 wire \u_core/u_data/_069_ ;
 wire \u_core/u_data/_070_ ;
 wire \u_core/u_data/_071_ ;
 wire \u_core/u_data/_072_ ;
 wire \u_core/u_regs/net182 ;
 wire \u_core/u_data/_074_ ;
 wire \u_core/u_data/_075_ ;
 wire \u_core/u_data/_076_ ;
 wire \u_core/u_data/_077_ ;
 wire \u_core/u_data/_078_ ;
 wire \u_core/u_control/net177 ;
 wire \u_core/u_data/_080_ ;
 wire \u_core/u_data/_081_ ;
 wire \u_core/u_data/_082_ ;
 wire \u_core/u_data/_083_ ;
 wire \u_core/u_data/_084_ ;
 wire \u_core/u_data/_085_ ;
 wire \u_core/u_data/_086_ ;
 wire \u_core/u_data/_087_ ;
 wire \u_core/u_data/_088_ ;
 wire \u_core/u_data/_089_ ;
 wire \u_core/u_data/_090_ ;
 wire \u_core/u_data/_091_ ;
 wire \u_core/u_data/_092_ ;
 wire \u_core/u_data/_093_ ;
 wire \u_core/u_data/_094_ ;
 wire \u_core/u_data/_095_ ;
 wire \u_core/u_data/_096_ ;
 wire \u_core/u_data/_097_ ;
 wire \u_core/u_data/_098_ ;
 wire \u_core/u_data/_099_ ;
 wire \u_core/u_data/_100_ ;
 wire \u_core/u_data/_101_ ;
 wire \u_core/u_data/_102_ ;
 wire \u_core/u_data/_103_ ;
 wire \u_core/u_data/_104_ ;
 wire \u_core/u_data/_105_ ;
 wire \u_core/u_data/_106_ ;
 wire \u_core/u_data/_107_ ;
 wire \u_core/u_data/_108_ ;
 wire \u_core/u_data/_109_ ;
 wire \u_core/u_data/_110_ ;
 wire \u_core/u_data/_111_ ;
 wire \u_core/u_data/_112_ ;
 wire \u_core/u_data/_113_ ;
 wire \u_core/u_data/_114_ ;
 wire \u_core/u_data/_115_ ;
 wire \u_core/u_data/_116_ ;
 wire \u_core/u_data/_117_ ;
 wire \u_core/u_data/_118_ ;
 wire \u_core/u_data/_119_ ;
 wire \u_core/u_data/_120_ ;
 wire \u_core/u_data/_121_ ;
 wire \u_core/u_data/_122_ ;
 wire \u_core/u_data/_123_ ;
 wire \u_core/u_data/net178 ;
 wire \u_core/u_data/_125_ ;
 wire \u_core/u_data/_126_ ;
 wire \u_core/u_data/_127_ ;
 wire \u_core/u_data/_128_ ;
 wire \u_core/u_data/_129_ ;
 wire \u_core/u_data/_130_ ;
 wire \u_core/u_data/_131_ ;
 wire \u_core/u_data/_132_ ;
 wire \u_core/u_data/_133_ ;
 wire \u_core/u_data/_134_ ;
 wire \u_core/u_data/_135_ ;
 wire \u_core/u_data/_136_ ;
 wire \u_core/u_data/_137_ ;
 wire \u_core/u_data/_138_ ;
 wire \u_core/u_data/_139_ ;
 wire \u_core/u_data/_140_ ;
 wire \u_core/u_data/_141_ ;
 wire \u_core/u_data/_142_ ;
 wire \u_core/u_data/_143_ ;
 wire \u_core/u_data/_144_ ;
 wire \u_core/u_data/_145_ ;
 wire \u_core/u_data/_146_ ;
 wire \u_core/u_data/_147_ ;
 wire \u_core/u_data/_148_ ;
 wire \u_core/u_data/_149_ ;
 wire \u_core/u_data/_150_ ;
 wire \u_core/u_data/_151_ ;
 wire \u_core/u_data/_152_ ;
 wire \u_core/u_data/_153_ ;
 wire \u_core/u_data/_154_ ;
 wire \u_core/u_data/_155_ ;
 wire \u_core/u_data/_156_ ;
 wire \u_core/u_data/_157_ ;
 wire \u_core/u_data/_158_ ;
 wire \u_core/u_data/_159_ ;
 wire \u_core/u_data/_160_ ;
 wire \u_core/u_data/_161_ ;
 wire \u_core/u_data/_162_ ;
 wire \u_core/u_data/_163_ ;
 wire \u_core/u_data/_164_ ;
 wire \u_core/u_data/_165_ ;
 wire \u_core/u_data/_166_ ;
 wire \u_core/u_data/_167_ ;
 wire \u_core/u_data/_168_ ;
 wire \u_core/u_data/_169_ ;
 wire \u_core/u_data/_170_ ;
 wire \u_core/u_data/_171_ ;
 wire \u_core/u_data/_172_ ;
 wire \u_core/u_data/_173_ ;
 wire \u_core/u_data/_174_ ;
 wire \u_core/u_data/_175_ ;
 wire \u_core/u_data/_176_ ;
 wire \u_core/u_data/_177_ ;
 wire \u_core/u_data/_178_ ;
 wire \u_core/u_data/_179_ ;
 wire \u_core/u_data/_180_ ;
 wire \u_core/u_data/_181_ ;
 wire \u_core/u_data/_182_ ;
 wire \u_core/u_data/_183_ ;
 wire \u_core/u_data/_184_ ;
 wire \u_core/u_data/_185_ ;
 wire \u_core/u_data/_186_ ;
 wire \u_core/u_data/_187_ ;
 wire \u_core/u_data/_188_ ;
 wire \u_core/u_data/_189_ ;
 wire \u_core/u_data/_190_ ;
 wire \u_core/u_data/_191_ ;
 wire \u_core/u_data/_192_ ;
 wire \u_core/u_data/_193_ ;
 wire \u_core/u_data/_194_ ;
 wire \u_core/u_data/_195_ ;
 wire \u_core/u_data/_196_ ;
 wire \u_core/u_data/_197_ ;
 wire \u_core/u_data/_198_ ;
 wire \u_core/u_data/_199_ ;
 wire \u_core/u_data/_200_ ;
 wire \u_core/u_data/_201_ ;
 wire \u_core/u_data/_202_ ;
 wire \u_core/u_data/_203_ ;
 wire \u_core/u_data/_204_ ;
 wire \u_core/u_data/_205_ ;
 wire \u_core/u_data/_206_ ;
 wire \u_core/u_data/_207_ ;
 wire \u_core/u_data/_208_ ;
 wire \u_core/u_data/_209_ ;
 wire \u_core/u_data/_210_ ;
 wire \u_core/u_data/_211_ ;
 wire \u_core/u_data/_212_ ;
 wire \u_core/u_data/_213_ ;
 wire \u_core/u_data/_214_ ;
 wire \u_core/u_data/_215_ ;
 wire \u_core/u_data/_216_ ;
 wire \u_core/u_data/_217_ ;
 wire \u_core/u_data/_218_ ;
 wire \u_core/u_data/_219_ ;
 wire \u_core/u_data/_220_ ;
 wire \u_core/u_data/_221_ ;
 wire \u_core/u_data/_222_ ;
 wire \u_core/u_data/_223_ ;
 wire \u_core/u_data/_224_ ;
 wire \u_core/u_data/_225_ ;
 wire \u_core/u_data/_226_ ;
 wire \u_core/u_data/_227_ ;
 wire \u_core/u_data/_228_ ;
 wire \u_core/u_data/_229_ ;
 wire \u_core/u_data/_230_ ;
 wire \u_core/u_data/_231_ ;
 wire \u_core/u_data/_232_ ;
 wire \u_core/u_data/_233_ ;
 wire \u_core/u_data/_234_ ;
 wire \u_core/u_data/_235_ ;
 wire \u_core/u_data/_236_ ;
 wire \u_core/u_data/_237_ ;
 wire \u_core/u_data/_238_ ;
 wire \u_core/u_data/_239_ ;
 wire \u_core/u_data/_240_ ;
 wire \u_core/u_data/_241_ ;
 wire \u_core/u_data/_242_ ;
 wire \u_core/u_data/_243_ ;
 wire \u_core/u_data/_244_ ;
 wire \u_core/u_data/_245_ ;
 wire \u_core/u_data/_246_ ;
 wire \u_core/u_data/_247_ ;
 wire \u_core/u_data/_248_ ;
 wire \u_core/u_data/_249_ ;
 wire \u_core/u_data/_250_ ;
 wire \u_core/u_data/_251_ ;
 wire \u_core/u_data/_252_ ;
 wire \u_core/u_data/_253_ ;
 wire \u_core/u_data/_254_ ;
 wire \u_core/u_data/_255_ ;
 wire \u_core/u_data/_256_ ;
 wire \u_core/u_data/_257_ ;
 wire \u_core/u_data/_258_ ;
 wire \u_core/u_data/_259_ ;
 wire \u_core/u_data/_260_ ;
 wire \u_core/u_data/net104 ;
 wire \u_core/u_data/_262_ ;
 wire \u_core/u_data/net102 ;
 wire \u_core/u_data/_264_ ;
 wire \u_core/u_data/_265_ ;
 wire \u_core/u_data/_266_ ;
 wire \u_core/u_data/u_ram/net105 ;
 wire \u_core/u_data/_268_ ;
 wire \u_core/u_data/_269_ ;
 wire \u_core/u_data/_270_ ;
 wire \u_core/u_data/_271_ ;
 wire \u_core/u_data/_272_ ;
 wire \u_core/u_data/_273_ ;
 wire \u_core/u_data/_274_ ;
 wire \u_core/u_data/_275_ ;
 wire \u_core/u_data/_276_ ;
 wire \u_core/u_data/_277_ ;
 wire \u_core/u_data/_278_ ;
 wire \u_core/u_data/_279_ ;
 wire \u_core/u_data/_280_ ;
 wire \u_core/u_data/_281_ ;
 wire \u_core/u_data/_282_ ;
 wire \u_core/u_data/_283_ ;
 wire \u_core/u_data/_284_ ;
 wire \u_core/u_data/_285_ ;
 wire \u_core/u_data/_286_ ;
 wire \u_core/u_data/_287_ ;
 wire \u_core/u_data/_288_ ;
 wire \u_core/u_data/_289_ ;
 wire \u_core/u_data/_290_ ;
 wire \u_core/u_data/_291_ ;
 wire \u_core/u_data/_292_ ;
 wire \u_core/u_data/_293_ ;
 wire \u_core/u_data/_294_ ;
 wire \u_core/u_data/_295_ ;
 wire \u_core/u_data/_296_ ;
 wire \u_core/u_data/_297_ ;
 wire \u_core/u_data/_298_ ;
 wire \u_core/u_data/_299_ ;
 wire \u_core/u_data/_300_ ;
 wire \u_core/u_data/_301_ ;
 wire \u_core/u_data/_302_ ;
 wire \u_core/u_data/_303_ ;
 wire \u_core/u_data/_304_ ;
 wire \u_core/u_data/_305_ ;
 wire \u_core/u_data/_306_ ;
 wire \u_core/u_data/_307_ ;
 wire \u_core/u_data/_308_ ;
 wire \u_core/u_data/_309_ ;
 wire \u_core/u_data/_310_ ;
 wire \u_core/u_data/_311_ ;
 wire \u_core/u_data/_312_ ;
 wire \u_core/u_data/_313_ ;
 wire \u_core/u_data/_314_ ;
 wire \u_core/u_data/up ;
 wire \u_core/u_data/u_next/_000_ ;
 wire \u_core/u_data/u_next/_001_ ;
 wire \u_core/u_data/u_next/_002_ ;
 wire \u_core/u_data/u_next/_003_ ;
 wire \u_core/u_data/u_next/_004_ ;
 wire \u_core/u_data/u_next/_005_ ;
 wire \u_core/u_data/u_next/_006_ ;
 wire \u_core/u_data/u_next/_007_ ;
 wire \u_core/u_data/u_next/_008_ ;
 wire \u_core/u_data/u_next/_009_ ;
 wire \u_core/u_data/u_next/_010_ ;
 wire \u_core/u_data/u_next/_011_ ;
 wire \u_core/u_data/u_next/_012_ ;
 wire \u_core/u_data/u_next/_013_ ;
 wire \u_core/u_data/u_next/_014_ ;
 wire \u_core/u_data/u_next/_015_ ;
 wire \u_core/u_data/u_next/_016_ ;
 wire \u_core/u_data/u_next/_017_ ;
 wire \u_core/u_data/u_next/_018_ ;
 wire \u_core/u_data/u_next/_019_ ;
 wire \u_core/u_data/u_next/_020_ ;
 wire \u_core/u_data/u_next/_021_ ;
 wire \u_core/u_data/u_next/_022_ ;
 wire \u_core/u_data/u_next/_023_ ;
 wire \u_core/u_data/u_next/_024_ ;
 wire \u_core/u_data/u_next/_025_ ;
 wire \u_core/u_data/u_next/_026_ ;
 wire \u_core/u_data/u_next/_027_ ;
 wire \u_core/u_data/u_next/_028_ ;
 wire \u_core/u_data/u_next/_029_ ;
 wire \u_core/u_data/u_next/_030_ ;
 wire \u_core/u_data/u_next/_031_ ;
 wire \u_core/u_data/u_next/_032_ ;
 wire \u_core/u_data/u_next/_033_ ;
 wire \u_core/u_data/u_next/_034_ ;
 wire \u_core/u_data/u_next/_035_ ;
 wire \u_core/u_data/u_next/_036_ ;
 wire \u_core/u_data/u_next/_037_ ;
 wire \u_core/u_data/u_next/_038_ ;
 wire \u_core/u_data/u_next/_039_ ;
 wire \u_core/u_data/u_next/_040_ ;
 wire \u_core/u_data/u_next/_041_ ;
 wire \u_core/u_data/u_next/_042_ ;
 wire \u_core/u_data/u_next/_043_ ;
 wire \u_core/u_data/u_next/_044_ ;
 wire \u_core/u_data/u_next/_045_ ;
 wire \u_core/u_data/u_next/_046_ ;
 wire \u_core/u_data/u_next/_047_ ;
 wire \u_core/u_data/u_next/_048_ ;
 wire \u_core/u_data/u_next/_049_ ;
 wire \u_core/u_data/u_next/_050_ ;
 wire \u_core/u_data/u_next/_051_ ;
 wire \u_core/u_data/u_next/_052_ ;
 wire \u_core/u_data/u_next/_053_ ;
 wire \u_core/u_data/u_next/_054_ ;
 wire \u_core/u_data/u_next/_055_ ;
 wire \u_core/u_data/u_next/_056_ ;
 wire \u_core/u_data/u_next/_057_ ;
 wire \u_core/u_data/u_next/_058_ ;
 wire \u_core/u_data/u_next/cout ;
 wire \u_core/u_data/u_ram/_0000_ ;
 wire \u_core/u_data/u_ram/_0001_ ;
 wire \u_core/u_data/u_ram/_0002_ ;
 wire \u_core/u_data/u_ram/_0003_ ;
 wire \u_core/u_data/u_ram/_0004_ ;
 wire \u_core/u_data/u_ram/_0005_ ;
 wire \u_core/u_data/u_ram/_0006_ ;
 wire \u_core/u_data/u_ram/_0007_ ;
 wire \u_core/u_data/u_ram/_0008_ ;
 wire \u_core/u_data/u_ram/_0009_ ;
 wire \u_core/u_data/u_ram/_0010_ ;
 wire \u_core/u_data/u_ram/_0011_ ;
 wire \u_core/u_data/u_ram/_0012_ ;
 wire \u_core/u_data/u_ram/_0013_ ;
 wire \u_core/u_data/u_ram/_0014_ ;
 wire \u_core/u_data/u_ram/_0015_ ;
 wire \u_core/u_data/u_ram/_0016_ ;
 wire \u_core/u_data/u_ram/_0017_ ;
 wire \u_core/u_data/u_ram/_0018_ ;
 wire \u_core/u_data/u_ram/_0019_ ;
 wire \u_core/u_data/u_ram/_0020_ ;
 wire \u_core/u_data/u_ram/_0021_ ;
 wire \u_core/u_data/u_ram/_0022_ ;
 wire \u_core/u_data/u_ram/_0023_ ;
 wire \u_core/u_data/u_ram/_0024_ ;
 wire \u_core/u_data/u_ram/_0025_ ;
 wire \u_core/u_data/u_ram/_0026_ ;
 wire \u_core/u_data/u_ram/_0027_ ;
 wire \u_core/u_data/u_ram/_0028_ ;
 wire \u_core/u_data/u_ram/_0029_ ;
 wire \u_core/u_data/u_ram/_0030_ ;
 wire \u_core/u_data/u_ram/_0031_ ;
 wire \u_core/u_data/u_ram/_0032_ ;
 wire \u_core/u_data/u_ram/_0033_ ;
 wire \u_core/u_data/u_ram/_0034_ ;
 wire \u_core/u_data/u_ram/_0035_ ;
 wire \u_core/u_data/u_ram/_0036_ ;
 wire \u_core/u_data/u_ram/_0037_ ;
 wire \u_core/u_data/u_ram/_0038_ ;
 wire \u_core/u_data/u_ram/_0039_ ;
 wire \u_core/u_data/u_ram/_0040_ ;
 wire \u_core/u_data/u_ram/_0041_ ;
 wire \u_core/u_data/u_ram/_0042_ ;
 wire \u_core/u_data/u_ram/_0043_ ;
 wire \u_core/u_data/u_ram/_0044_ ;
 wire \u_core/u_data/u_ram/_0045_ ;
 wire \u_core/u_data/u_ram/_0046_ ;
 wire \u_core/u_data/u_ram/_0047_ ;
 wire \u_core/u_data/u_ram/_0048_ ;
 wire \u_core/u_data/u_ram/_0049_ ;
 wire \u_core/u_data/u_ram/_0050_ ;
 wire \u_core/u_data/u_ram/_0051_ ;
 wire \u_core/u_data/u_ram/_0052_ ;
 wire \u_core/u_data/u_ram/_0053_ ;
 wire \u_core/u_data/u_ram/_0054_ ;
 wire \u_core/u_data/u_ram/_0055_ ;
 wire \u_core/u_data/u_ram/_0056_ ;
 wire \u_core/u_data/u_ram/_0057_ ;
 wire \u_core/u_data/u_ram/_0058_ ;
 wire \u_core/u_data/u_ram/_0059_ ;
 wire \u_core/u_data/u_ram/_0060_ ;
 wire \u_core/u_data/u_ram/_0061_ ;
 wire \u_core/u_data/u_ram/_0062_ ;
 wire \u_core/u_data/u_ram/_0063_ ;
 wire \u_core/u_data/u_ram/_0064_ ;
 wire \u_core/u_data/u_ram/_0065_ ;
 wire \u_core/u_data/u_ram/_0066_ ;
 wire \u_core/u_data/u_ram/_0067_ ;
 wire \u_core/u_data/u_ram/_0068_ ;
 wire \u_core/u_data/u_ram/_0069_ ;
 wire \u_core/u_data/u_ram/_0070_ ;
 wire \u_core/u_data/u_ram/_0071_ ;
 wire \u_core/u_data/u_ram/_0072_ ;
 wire \u_core/u_data/u_ram/_0073_ ;
 wire \u_core/u_data/u_ram/_0074_ ;
 wire \u_core/u_data/u_ram/_0075_ ;
 wire \u_core/u_data/u_ram/_0076_ ;
 wire \u_core/u_data/u_ram/_0077_ ;
 wire \u_core/u_data/u_ram/_0078_ ;
 wire \u_core/u_data/u_ram/_0079_ ;
 wire \u_core/u_data/u_ram/_0080_ ;
 wire \u_core/u_data/u_ram/_0081_ ;
 wire \u_core/u_data/u_ram/_0082_ ;
 wire \u_core/u_data/u_ram/_0083_ ;
 wire \u_core/u_data/u_ram/_0084_ ;
 wire \u_core/u_data/u_ram/_0085_ ;
 wire \u_core/u_data/u_ram/_0086_ ;
 wire \u_core/u_data/u_ram/_0087_ ;
 wire \u_core/u_data/u_ram/_0088_ ;
 wire \u_core/u_data/u_ram/_0089_ ;
 wire \u_core/u_data/u_ram/_0090_ ;
 wire \u_core/u_data/u_ram/_0091_ ;
 wire \u_core/u_data/u_ram/_0092_ ;
 wire \u_core/u_data/u_ram/_0093_ ;
 wire \u_core/u_data/u_ram/_0094_ ;
 wire \u_core/u_data/u_ram/_0095_ ;
 wire \u_core/u_data/u_ram/_0096_ ;
 wire \u_core/u_data/u_ram/_0097_ ;
 wire \u_core/u_data/u_ram/_0098_ ;
 wire \u_core/u_data/u_ram/_0099_ ;
 wire \u_core/u_data/u_ram/_0100_ ;
 wire \u_core/u_data/u_ram/_0101_ ;
 wire \u_core/u_data/u_ram/_0102_ ;
 wire \u_core/u_data/u_ram/_0103_ ;
 wire \u_core/u_data/u_ram/_0104_ ;
 wire \u_core/u_data/u_ram/_0105_ ;
 wire \u_core/u_data/u_ram/_0106_ ;
 wire \u_core/u_data/u_ram/_0107_ ;
 wire \u_core/u_data/u_ram/_0108_ ;
 wire \u_core/u_data/u_ram/_0109_ ;
 wire \u_core/u_data/u_ram/_0110_ ;
 wire \u_core/u_data/u_ram/_0111_ ;
 wire \u_core/u_data/u_ram/_0112_ ;
 wire \u_core/u_data/u_ram/_0113_ ;
 wire \u_core/u_data/u_ram/_0114_ ;
 wire \u_core/u_data/u_ram/_0115_ ;
 wire \u_core/u_data/u_ram/_0116_ ;
 wire \u_core/u_data/u_ram/_0117_ ;
 wire \u_core/u_data/u_ram/_0118_ ;
 wire \u_core/u_data/u_ram/_0119_ ;
 wire \u_core/u_data/u_ram/_0120_ ;
 wire \u_core/u_data/u_ram/_0121_ ;
 wire \u_core/u_data/u_ram/_0122_ ;
 wire \u_core/u_data/u_ram/_0123_ ;
 wire \u_core/u_data/u_ram/_0124_ ;
 wire \u_core/u_data/u_ram/_0125_ ;
 wire \u_core/u_data/u_ram/_0126_ ;
 wire \u_core/u_data/u_ram/_0127_ ;
 wire \u_core/u_data/u_ram/_0128_ ;
 wire \u_core/u_data/u_ram/_0129_ ;
 wire \u_core/u_data/u_ram/_0130_ ;
 wire \u_core/u_data/u_ram/_0131_ ;
 wire \u_core/u_data/u_ram/_0132_ ;
 wire \u_core/u_data/u_ram/_0133_ ;
 wire \u_core/u_data/u_ram/_0134_ ;
 wire \u_core/u_data/u_ram/_0135_ ;
 wire \u_core/u_data/u_ram/_0136_ ;
 wire \u_core/u_data/u_ram/_0137_ ;
 wire \u_core/u_data/u_ram/_0138_ ;
 wire \u_core/u_data/u_ram/_0139_ ;
 wire \u_core/u_data/u_ram/_0140_ ;
 wire \u_core/u_data/u_ram/_0141_ ;
 wire \u_core/u_data/u_ram/_0142_ ;
 wire \u_core/u_data/u_ram/_0143_ ;
 wire \u_core/u_data/u_ram/_0144_ ;
 wire \u_core/u_data/u_ram/_0145_ ;
 wire \u_core/u_data/u_ram/_0146_ ;
 wire \u_core/u_data/u_ram/_0147_ ;
 wire \u_core/u_data/u_ram/_0148_ ;
 wire \u_core/u_data/u_ram/_0149_ ;
 wire \u_core/u_data/u_ram/_0150_ ;
 wire \u_core/u_data/u_ram/_0151_ ;
 wire \u_core/u_data/u_ram/_0152_ ;
 wire \u_core/u_data/u_ram/_0153_ ;
 wire \u_core/u_data/u_ram/_0154_ ;
 wire \u_core/u_data/u_ram/_0155_ ;
 wire \u_core/u_data/u_ram/_0156_ ;
 wire \u_core/u_data/u_ram/_0157_ ;
 wire \u_core/u_data/u_ram/_0158_ ;
 wire \u_core/u_data/u_ram/_0159_ ;
 wire \u_core/u_data/u_ram/_0160_ ;
 wire \u_core/u_data/u_ram/_0161_ ;
 wire \u_core/u_data/u_ram/_0162_ ;
 wire \u_core/u_data/u_ram/_0163_ ;
 wire \u_core/u_data/u_ram/_0164_ ;
 wire \u_core/u_data/u_ram/_0165_ ;
 wire \u_core/u_data/u_ram/_0166_ ;
 wire \u_core/u_data/u_ram/_0167_ ;
 wire \u_core/u_data/u_ram/_0168_ ;
 wire \u_core/u_data/u_ram/_0169_ ;
 wire \u_core/u_data/u_ram/_0170_ ;
 wire \u_core/u_data/u_ram/_0171_ ;
 wire \u_core/u_data/u_ram/_0172_ ;
 wire \u_core/u_data/u_ram/_0173_ ;
 wire \u_core/u_data/u_ram/_0174_ ;
 wire \u_core/u_data/u_ram/_0175_ ;
 wire \u_core/u_data/u_ram/_0176_ ;
 wire \u_core/u_data/u_ram/_0177_ ;
 wire \u_core/u_data/u_ram/_0178_ ;
 wire \u_core/u_data/u_ram/_0179_ ;
 wire \u_core/u_data/u_ram/_0180_ ;
 wire \u_core/u_data/u_ram/_0181_ ;
 wire \u_core/u_data/u_ram/_0182_ ;
 wire \u_core/u_data/u_ram/_0183_ ;
 wire \u_core/u_data/u_ram/_0184_ ;
 wire \u_core/u_data/u_ram/_0185_ ;
 wire \u_core/u_data/u_ram/_0186_ ;
 wire \u_core/u_data/u_ram/_0187_ ;
 wire \u_core/u_data/u_ram/_0188_ ;
 wire \u_core/u_data/u_ram/_0189_ ;
 wire \u_core/u_data/u_ram/_0190_ ;
 wire \u_core/u_data/u_ram/_0191_ ;
 wire \u_core/u_data/u_ram/_0192_ ;
 wire \u_core/u_data/u_ram/_0193_ ;
 wire \u_core/u_data/u_ram/_0194_ ;
 wire \u_core/u_data/u_ram/_0195_ ;
 wire \u_core/u_data/u_ram/_0196_ ;
 wire \u_core/u_data/u_ram/_0197_ ;
 wire \u_core/u_data/u_ram/_0198_ ;
 wire \u_core/u_data/u_ram/_0199_ ;
 wire \u_core/u_data/u_ram/_0200_ ;
 wire \u_core/u_data/u_ram/_0201_ ;
 wire \u_core/u_data/u_ram/_0202_ ;
 wire \u_core/u_data/u_ram/_0203_ ;
 wire \u_core/u_data/u_ram/_0204_ ;
 wire \u_core/u_data/u_ram/_0205_ ;
 wire \u_core/u_data/u_ram/_0206_ ;
 wire \u_core/u_data/u_ram/_0207_ ;
 wire \u_core/u_data/u_ram/_0208_ ;
 wire \u_core/u_data/u_ram/_0209_ ;
 wire \u_core/u_data/u_ram/_0210_ ;
 wire \u_core/u_data/u_ram/_0211_ ;
 wire \u_core/u_data/u_ram/_0212_ ;
 wire \u_core/u_data/u_ram/_0213_ ;
 wire \u_core/u_data/u_ram/_0214_ ;
 wire \u_core/u_data/u_ram/_0215_ ;
 wire \u_core/u_data/u_ram/_0216_ ;
 wire \u_core/u_data/u_ram/_0217_ ;
 wire \u_core/u_data/u_ram/_0218_ ;
 wire \u_core/u_data/u_ram/_0219_ ;
 wire \u_core/u_data/u_ram/_0220_ ;
 wire \u_core/u_data/u_ram/_0221_ ;
 wire \u_core/u_data/u_ram/_0222_ ;
 wire \u_core/u_data/u_ram/_0223_ ;
 wire \u_core/u_data/u_ram/_0224_ ;
 wire \u_core/u_data/u_ram/_0225_ ;
 wire \u_core/u_data/u_ram/_0226_ ;
 wire \u_core/u_data/u_ram/_0227_ ;
 wire \u_core/u_data/u_ram/_0228_ ;
 wire \u_core/u_data/u_ram/_0229_ ;
 wire \u_core/u_data/u_ram/_0230_ ;
 wire \u_core/u_data/u_ram/_0231_ ;
 wire \u_core/u_data/u_ram/_0232_ ;
 wire \u_core/u_data/u_ram/_0233_ ;
 wire \u_core/u_data/u_ram/_0234_ ;
 wire \u_core/u_data/u_ram/_0235_ ;
 wire \u_core/u_data/u_ram/_0236_ ;
 wire \u_core/u_data/u_ram/_0237_ ;
 wire \u_core/u_data/u_ram/_0238_ ;
 wire \u_core/u_data/u_ram/_0239_ ;
 wire \u_core/u_data/u_ram/_0240_ ;
 wire \u_core/u_data/u_ram/_0241_ ;
 wire \u_core/u_data/u_ram/_0242_ ;
 wire \u_core/u_data/u_ram/_0243_ ;
 wire \u_core/u_data/u_ram/_0244_ ;
 wire \u_core/u_data/u_ram/_0245_ ;
 wire \u_core/u_data/u_ram/_0246_ ;
 wire \u_core/u_data/u_ram/_0247_ ;
 wire \u_core/u_data/u_ram/_0248_ ;
 wire \u_core/u_data/u_ram/_0249_ ;
 wire \u_core/u_data/u_ram/_0250_ ;
 wire \u_core/u_data/u_ram/_0251_ ;
 wire \u_core/u_data/u_ram/_0252_ ;
 wire \u_core/u_data/u_ram/_0253_ ;
 wire \u_core/u_data/u_ram/_0254_ ;
 wire \u_core/u_data/u_ram/_0255_ ;
 wire \u_core/u_data/u_ram/_0256_ ;
 wire \u_core/net129 ;
 wire \u_core/u_data/net161 ;
 wire \u_core/u_data/net156 ;
 wire clknet_leaf_6_clk_regs;
 wire clknet_leaf_5_clk_regs;
 wire \u_core/u_data/u_ram/_0262_ ;
 wire \u_core/u_data/u_ram/_0263_ ;
 wire \u_core/u_data/u_ram/_0264_ ;
 wire \u_core/u_data/net116 ;
 wire \u_core/u_data/net154 ;
 wire \u_core/u_data/net170 ;
 wire \u_core/u_data/u_ram/_0268_ ;
 wire \u_core/u_data/u_ram/_0269_ ;
 wire \u_core/u_data/u_ram/_0270_ ;
 wire \u_core/u_data/u_ram/_0271_ ;
 wire \u_core/u_data/net115 ;
 wire \u_core/u_data/u_next/net153 ;
 wire clknet_leaf_4_clk_regs;
 wire \u_core/u_data/u_ram/_0275_ ;
 wire \u_core/u_data/u_ram/_0276_ ;
 wire \u_core/u_data/u_next/net128 ;
 wire \u_core/u_data/net160 ;
 wire io_addr_2151;
 wire \u_core/u_data/u_ram/_0280_ ;
 wire \u_core/u_data/u_ram/_0281_ ;
 wire \u_core/u_data/u_ram/net113 ;
 wire \u_core/u_data/u_ram/_0283_ ;
 wire \u_core/u_data/u_ram/_0284_ ;
 wire \u_core/u_data/u_ram/_0285_ ;
 wire \u_core/u_data/u_ram/net111 ;
 wire \u_core/u_data/u_ram/_0287_ ;
 wire \u_core/u_data/u_ram/_0288_ ;
 wire \u_core/u_data/u_ram/net108 ;
 wire \u_core/u_data/u_ram/_0290_ ;
 wire \u_core/u_data/u_ram/_0291_ ;
 wire \u_core/u_data/u_ram/net107 ;
 wire \u_core/u_data/u_ram/_0293_ ;
 wire \u_core/u_data/u_ram/_0294_ ;
 wire \u_core/u_data/u_ram/_0295_ ;
 wire clknet_leaf_3_clk_regs;
 wire \u_core/u_data/u_ram/_0298_ ;
 wire \u_core/u_data/u_ram/_0299_ ;
 wire \u_core/u_data/u_ram/_0300_ ;
 wire \u_core/u_data/u_ram/_0301_ ;
 wire \u_core/u_data/u_ram/_0302_ ;
 wire \u_core/u_data/u_ram/_0303_ ;
 wire \u_core/net155 ;
 wire clk_regs;
 wire \u_core/u_data/u_ram/_0306_ ;
 wire \u_core/u_data/u_ram/_0307_ ;
 wire \u_core/u_data/u_ram/_0308_ ;
 wire \u_core/u_data/u_ram/_0309_ ;
 wire \u_core/u_data/u_ram/_0310_ ;
 wire \u_core/u_data/u_ram/_0311_ ;
 wire \u_core/u_data/u_ram/_0312_ ;
 wire \u_core/u_data/u_ram/_0313_ ;
 wire \u_core/u_data/u_ram/_0314_ ;
 wire \u_core/u_data/u_ram/_0315_ ;
 wire \u_core/u_data/u_ram/_0316_ ;
 wire \u_core/u_data/u_ram/_0317_ ;
 wire \u_core/u_data/u_ram/_0318_ ;
 wire \u_core/u_data/u_ram/_0319_ ;
 wire \u_core/u_data/u_ram/_0320_ ;
 wire \u_core/u_data/u_ram/_0321_ ;
 wire \u_core/u_data/u_ram/_0322_ ;
 wire \u_core/u_data/u_ram/_0323_ ;
 wire \u_core/u_data/u_ram/_0324_ ;
 wire \u_core/u_data/u_ram/_0325_ ;
 wire \u_core/u_data/u_ram/_0326_ ;
 wire \u_core/u_data/u_ram/_0327_ ;
 wire \u_core/u_data/u_ram/_0328_ ;
 wire \u_core/u_data/u_ram/_0329_ ;
 wire \u_core/u_data/u_ram/_0330_ ;
 wire \u_core/u_data/u_ram/_0331_ ;
 wire \u_core/u_data/u_ram/_0332_ ;
 wire \u_core/u_data/u_ram/_0333_ ;
 wire \u_core/u_data/u_ram/_0334_ ;
 wire \u_core/u_data/u_ram/_0335_ ;
 wire \u_core/u_data/u_ram/_0336_ ;
 wire \u_core/u_data/u_ram/_0337_ ;
 wire \u_core/u_data/u_ram/_0338_ ;
 wire \u_core/u_data/u_ram/_0339_ ;
 wire \u_core/u_data/u_ram/_0340_ ;
 wire \u_core/u_data/u_ram/_0341_ ;
 wire \u_core/u_data/u_ram/_0342_ ;
 wire \u_core/u_data/u_ram/_0343_ ;
 wire \u_core/u_data/u_ram/_0344_ ;
 wire \u_core/u_data/u_ram/_0345_ ;
 wire \u_core/u_data/u_ram/_0346_ ;
 wire \u_core/u_data/u_ram/_0347_ ;
 wire \u_core/u_data/u_ram/_0348_ ;
 wire \u_core/u_data/u_ram/_0349_ ;
 wire \u_core/u_data/u_ram/_0350_ ;
 wire \u_core/u_data/u_ram/_0351_ ;
 wire \u_core/u_data/u_ram/_0352_ ;
 wire \u_core/u_data/u_ram/_0353_ ;
 wire \u_core/u_data/u_ram/_0354_ ;
 wire \u_core/u_data/u_ram/_0355_ ;
 wire \u_core/u_data/u_ram/_0356_ ;
 wire \u_core/u_data/u_ram/_0357_ ;
 wire \u_core/u_data/u_ram/_0358_ ;
 wire \u_core/u_data/u_ram/_0359_ ;
 wire \u_core/u_data/u_ram/_0360_ ;
 wire \u_core/u_data/u_ram/_0361_ ;
 wire \u_core/u_data/u_ram/_0362_ ;
 wire \u_core/u_data/u_ram/_0363_ ;
 wire \u_core/u_data/u_ram/_0364_ ;
 wire \u_core/u_data/u_ram/_0365_ ;
 wire \u_core/u_data/u_ram/_0366_ ;
 wire \u_core/u_data/u_ram/_0367_ ;
 wire \u_core/u_data/u_ram/_0368_ ;
 wire \u_core/u_data/u_ram/_0369_ ;
 wire \u_core/u_data/u_ram/_0370_ ;
 wire \u_core/u_data/u_ram/_0371_ ;
 wire \u_core/u_data/u_ram/_0372_ ;
 wire \u_core/u_data/u_ram/_0373_ ;
 wire \u_core/u_data/u_ram/_0374_ ;
 wire \u_core/u_data/u_ram/_0375_ ;
 wire \u_core/u_data/u_ram/_0376_ ;
 wire \u_core/u_data/u_ram/_0377_ ;
 wire \u_core/u_data/u_ram/_0378_ ;
 wire \u_core/u_data/u_ram/_0379_ ;
 wire clknet_leaf_2_clk_regs;
 wire \u_core/u_data/u_ram/_0381_ ;
 wire \u_core/u_data/u_ram/_0382_ ;
 wire \u_core/u_data/u_ram/_0383_ ;
 wire \u_core/u_data/net118 ;
 wire \u_core/u_data/u_ram/_0385_ ;
 wire \u_core/u_data/u_ram/net148 ;
 wire \u_core/u_data/net159 ;
 wire \u_core/u_data/net127 ;
 wire \u_core/u_data/u_ram/net109 ;
 wire \u_core/u_data/u_ram/_0390_ ;
 wire \u_core/u_data/u_ram/_0391_ ;
 wire \u_core/u_data/u_ram/net147 ;
 wire \u_core/u_data/net130 ;
 wire \u_core/u_data/u_ram/net149 ;
 wire \u_core/u_data/u_ram/_0395_ ;
 wire \u_core/u_data/u_ram/_0396_ ;
 wire \u_core/u_data/u_ram/net126 ;
 wire \u_core/u_data/u_ram/_0398_ ;
 wire \u_core/net119 ;
 wire \u_core/u_data/u_ram/_0400_ ;
 wire \u_core/u_data/net162 ;
 wire \u_core/u_data/u_ram/net146 ;
 wire \u_core/net134 ;
 wire \u_core/net135 ;
 wire clknet_leaf_1_clk_regs;
 wire \u_core/u_data/u_ram/net145 ;
 wire \u_core/u_data/net158 ;
 wire \u_core/u_data/u_ram/_0408_ ;
 wire \u_core/u_data/net163 ;
 wire \u_core/u_data/u_ram/_0410_ ;
 wire \u_core/u_data/u_ram/_0411_ ;
 wire \u_core/u_data/u_ram/_0412_ ;
 wire \u_core/u_data/u_ram/_0413_ ;
 wire \u_core/u_data/u_ram/_0414_ ;
 wire \u_core/u_data/u_ram/_0415_ ;
 wire \u_core/u_data/u_ram/_0416_ ;
 wire \u_core/u_data/net164 ;
 wire \u_core/u_data/u_ram/_0418_ ;
 wire \u_core/u_data/u_ram/_0419_ ;
 wire \u_core/u_data/u_ram/_0420_ ;
 wire \u_core/u_data/net165 ;
 wire \u_core/u_data/u_ram/_0422_ ;
 wire \u_core/u_data/u_ram/_0423_ ;
 wire \u_core/u_data/u_ram/_0424_ ;
 wire \u_core/u_data/u_ram/_0425_ ;
 wire \u_core/u_data/u_ram/_0426_ ;
 wire \u_core/net121 ;
 wire \u_core/u_data/u_ram/net136 ;
 wire \u_core/u_data/net157 ;
 wire \u_core/u_data/u_ram/net125 ;
 wire \u_core/u_data/u_ram/_0431_ ;
 wire \u_core/net144 ;
 wire \u_core/u_data/u_ram/net123 ;
 wire \u_core/net122 ;
 wire \u_core/u_data/u_ram/_0435_ ;
 wire \u_core/u_data/u_ram/_0436_ ;
 wire \u_core/u_data/u_ram/_0437_ ;
 wire \u_core/u_data/u_ram/_0438_ ;
 wire \u_core/net120 ;
 wire \u_core/u_data/u_ram/_0440_ ;
 wire clknet_leaf_0_clk_regs;
 wire \u_core/u_data/u_ram/_0442_ ;
 wire \u_core/u_data/u_ram/_0443_ ;
 wire \u_core/u_data/u_ram/_0444_ ;
 wire \u_core/u_data/u_ram/_0445_ ;
 wire \u_core/u_data/u_ram/_0446_ ;
 wire \u_core/u_data/net169 ;
 wire \u_core/u_data/u_ram/_0448_ ;
 wire \u_core/u_data/net166 ;
 wire \u_core/u_data/u_ram/_0450_ ;
 wire \u_core/u_data/u_ram/_0451_ ;
 wire \u_core/u_data/u_ram/_0452_ ;
 wire \u_core/u_data/u_ram/_0453_ ;
 wire \u_core/u_data/net133 ;
 wire \u_core/u_data/net132 ;
 wire \u_core/u_data/u_next/net131 ;
 wire \u_core/u_fetch/_000_ ;
 wire \u_core/u_fetch/_001_ ;
 wire \u_core/u_fetch/_002_ ;
 wire \u_core/u_fetch/_003_ ;
 wire \u_core/u_fetch/_004_ ;
 wire \u_core/u_fetch/_005_ ;
 wire \u_core/u_fetch/_006_ ;
 wire \u_core/u_fetch/_007_ ;
 wire \u_core/u_fetch/_008_ ;
 wire \u_core/u_fetch/_009_ ;
 wire \u_core/u_fetch/_010_ ;
 wire \u_core/u_fetch/_011_ ;
 wire \u_core/u_fetch/_012_ ;
 wire \u_core/u_fetch/_013_ ;
 wire \u_core/u_fetch/_014_ ;
 wire \u_core/u_fetch/_015_ ;
 wire \u_core/u_fetch/_016_ ;
 wire \u_core/u_fetch/_017_ ;
 wire \u_core/u_fetch/_018_ ;
 wire \u_core/u_fetch/_019_ ;
 wire \u_core/u_fetch/_020_ ;
 wire \u_core/u_fetch/_021_ ;
 wire \u_core/u_fetch/_022_ ;
 wire \u_core/u_fetch/_023_ ;
 wire \u_core/u_fetch/_024_ ;
 wire \u_core/u_fetch/_025_ ;
 wire \u_core/u_fetch/_026_ ;
 wire \u_core/u_fetch/_027_ ;
 wire \u_core/u_fetch/_028_ ;
 wire \u_core/u_fetch/_029_ ;
 wire \u_core/u_fetch/_030_ ;
 wire \u_core/u_fetch/_031_ ;
 wire \u_core/u_fetch/_032_ ;
 wire \u_core/u_fetch/_033_ ;
 wire \u_core/u_fetch/_034_ ;
 wire \u_core/u_fetch/_035_ ;
 wire \u_core/u_fetch/_036_ ;
 wire \u_core/u_fetch/_037_ ;
 wire \u_core/u_fetch/_038_ ;
 wire \u_core/u_fetch/_039_ ;
 wire \u_core/u_fetch/_040_ ;
 wire \u_core/u_data/u_ram/net138 ;
 wire \u_core/u_fetch/_042_ ;
 wire \u_core/u_fetch/_043_ ;
 wire \u_core/u_fetch/_044_ ;
 wire \u_core/u_fetch/_045_ ;
 wire \u_core/u_fetch/_046_ ;
 wire \u_core/u_fetch/_047_ ;
 wire \u_core/u_fetch/_048_ ;
 wire \u_core/u_fetch/_049_ ;
 wire \u_core/u_fetch/_050_ ;
 wire \u_core/u_fetch/_051_ ;
 wire \u_core/u_fetch/_052_ ;
 wire \u_core/u_fetch/_053_ ;
 wire \u_core/u_fetch/_054_ ;
 wire clknet_1_0__leaf_clk_regs;
 wire \u_core/u_fetch/_056_ ;
 wire \u_core/u_fetch/_057_ ;
 wire \u_core/u_fetch/_058_ ;
 wire \u_core/u_fetch/_059_ ;
 wire \u_core/u_fetch/_060_ ;
 wire \u_core/u_fetch/_061_ ;
 wire \u_core/u_fetch/_062_ ;
 wire \u_core/u_fetch/_063_ ;
 wire \u_core/u_fetch/_064_ ;
 wire \u_core/u_fetch/_065_ ;
 wire \u_core/u_fetch/_066_ ;
 wire \u_core/u_fetch/_067_ ;
 wire \u_core/u_fetch/_068_ ;
 wire \u_core/u_fetch/_069_ ;
 wire \u_core/u_fetch/_070_ ;
 wire \u_core/u_fetch/_071_ ;
 wire \u_core/u_fetch/_072_ ;
 wire \u_core/u_fetch/_073_ ;
 wire \u_core/u_fetch/_074_ ;
 wire \u_core/u_fetch/_075_ ;
 wire \u_core/u_fetch/_076_ ;
 wire \u_core/u_fetch/_077_ ;
 wire \u_core/u_fetch/_078_ ;
 wire \u_core/u_fetch/_079_ ;
 wire \u_core/u_fetch/_080_ ;
 wire \u_core/u_fetch/_081_ ;
 wire \u_core/u_fetch/_082_ ;
 wire \u_core/u_fetch/_083_ ;
 wire \u_core/u_fetch/_084_ ;
 wire \u_core/u_fetch/_085_ ;
 wire \u_core/u_fetch/_086_ ;
 wire \u_core/u_fetch/_087_ ;
 wire \u_core/u_fetch/_088_ ;
 wire \u_core/u_fetch/_089_ ;
 wire \u_core/u_fetch/_090_ ;
 wire \u_core/u_fetch/_091_ ;
 wire \u_core/u_fetch/_092_ ;
 wire \u_core/u_fetch/_093_ ;
 wire \u_core/u_fetch/_094_ ;
 wire \u_core/u_fetch/_095_ ;
 wire \u_core/u_fetch/_096_ ;
 wire \u_core/u_fetch/_097_ ;
 wire \u_core/u_fetch/_098_ ;
 wire \u_core/u_fetch/_099_ ;
 wire \u_core/u_fetch/_100_ ;
 wire \u_core/u_fetch/_101_ ;
 wire \u_core/u_fetch/_102_ ;
 wire \u_core/u_fetch/_103_ ;
 wire \u_core/u_fetch/_104_ ;
 wire \u_core/u_fetch/_105_ ;
 wire \u_core/u_fetch/_106_ ;
 wire \u_core/u_fetch/nvm_then ;
 wire \u_core/u_regs/_000_ ;
 wire \u_core/u_regs/_001_ ;
 wire \u_core/u_regs/_002_ ;
 wire \u_core/u_regs/_003_ ;
 wire \u_core/u_regs/_004_ ;
 wire \u_core/u_regs/_005_ ;
 wire \u_core/u_regs/_006_ ;
 wire \u_core/u_regs/_007_ ;
 wire \u_core/u_regs/_008_ ;
 wire \u_core/u_regs/_009_ ;
 wire \u_core/u_regs/_010_ ;
 wire \u_core/u_regs/_011_ ;
 wire \u_core/u_regs/_012_ ;
 wire \u_core/u_regs/_013_ ;
 wire \u_core/u_regs/_014_ ;
 wire \u_core/u_regs/_015_ ;
 wire \u_core/u_regs/_016_ ;
 wire \u_core/u_regs/_017_ ;
 wire \u_core/u_regs/_018_ ;
 wire \u_core/u_regs/_019_ ;
 wire \u_core/u_regs/_020_ ;
 wire \u_core/u_regs/_021_ ;
 wire \u_core/u_regs/_022_ ;
 wire \u_core/u_regs/_023_ ;
 wire \u_core/u_regs/_024_ ;
 wire \u_core/u_regs/_025_ ;
 wire \u_core/u_regs/_026_ ;
 wire \u_core/u_regs/_027_ ;
 wire \u_core/u_regs/_028_ ;
 wire \u_core/u_regs/_029_ ;
 wire \u_core/u_regs/_030_ ;
 wire \u_core/u_regs/_031_ ;
 wire \u_core/u_regs/_032_ ;
 wire \u_core/u_regs/_033_ ;
 wire \u_core/u_regs/_034_ ;
 wire \u_core/u_regs/_035_ ;
 wire \u_core/u_regs/_036_ ;
 wire \u_core/u_regs/_037_ ;
 wire \u_core/u_regs/_038_ ;
 wire \u_core/u_regs/_039_ ;
 wire \u_core/u_regs/_040_ ;
 wire \u_core/u_regs/_041_ ;
 wire \u_core/u_regs/_042_ ;
 wire \u_core/u_regs/_043_ ;
 wire \u_core/u_regs/_044_ ;
 wire \u_core/u_regs/_045_ ;
 wire \u_core/u_regs/_046_ ;
 wire \u_core/u_regs/_047_ ;
 wire \u_core/u_regs/_048_ ;
 wire \u_core/u_regs/_049_ ;
 wire \u_core/u_regs/_050_ ;
 wire \u_core/u_regs/_051_ ;
 wire \u_core/u_regs/_052_ ;
 wire \u_core/u_regs/_053_ ;
 wire \u_core/u_regs/_054_ ;
 wire \u_core/u_regs/_055_ ;
 wire \u_core/u_regs/_056_ ;
 wire \u_core/u_regs/_057_ ;
 wire \u_core/u_regs/_058_ ;
 wire \u_core/u_regs/_059_ ;
 wire \u_core/u_regs/_060_ ;
 wire \u_core/u_regs/_061_ ;
 wire \u_core/u_regs/_062_ ;
 wire \u_core/u_regs/_063_ ;
 wire \u_core/u_regs/_064_ ;
 wire \u_core/u_regs/_065_ ;
 wire \u_core/u_regs/_066_ ;
 wire \u_core/u_regs/_067_ ;
 wire \u_core/u_regs/_068_ ;
 wire \u_core/u_regs/_069_ ;
 wire \u_core/u_regs/_070_ ;
 wire \u_core/u_regs/_071_ ;
 wire \u_core/u_regs/_072_ ;
 wire \u_core/u_regs/_073_ ;
 wire \u_core/u_regs/_074_ ;
 wire \u_core/u_regs/_075_ ;
 wire \u_core/u_regs/_076_ ;
 wire \u_core/u_regs/_077_ ;
 wire \u_core/u_regs/_078_ ;
 wire \u_core/u_regs/_079_ ;
 wire \u_core/u_regs/_080_ ;
 wire \u_core/u_regs/_081_ ;
 wire \u_core/u_regs/_082_ ;
 wire \u_core/u_regs/_083_ ;
 wire \u_core/u_regs/_084_ ;
 wire \u_core/u_regs/_085_ ;
 wire \u_core/u_regs/_086_ ;
 wire \u_core/u_regs/_087_ ;
 wire \u_core/u_regs/_088_ ;
 wire \u_core/u_regs/_089_ ;
 wire \u_core/u_regs/_090_ ;
 wire \u_core/u_regs/_091_ ;
 wire \u_core/u_regs/_092_ ;
 wire \u_core/u_regs/_093_ ;
 wire \u_core/u_regs/_094_ ;
 wire \u_core/u_regs/_095_ ;
 wire \u_core/u_regs/_096_ ;
 wire \u_core/u_regs/_097_ ;
 wire \u_core/u_regs/_098_ ;
 wire \u_core/u_regs/_099_ ;
 wire \u_core/u_regs/_100_ ;
 wire \u_core/u_regs/_101_ ;
 wire \u_core/u_regs/_102_ ;
 wire \u_core/u_regs/_103_ ;
 wire \u_core/u_regs/_104_ ;
 wire \u_core/u_regs/_105_ ;
 wire \u_core/u_regs/_106_ ;
 wire \u_core/u_regs/_107_ ;
 wire \u_core/u_regs/_108_ ;
 wire \u_core/u_regs/_109_ ;
 wire \u_core/u_regs/_110_ ;
 wire \u_core/u_regs/_111_ ;
 wire \u_core/u_regs/_112_ ;
 wire \u_core/u_regs/_113_ ;
 wire \u_core/u_regs/_114_ ;
 wire \u_core/u_regs/_115_ ;
 wire \u_core/u_regs/_116_ ;
 wire \u_core/u_regs/_117_ ;
 wire \u_core/u_regs/_118_ ;
 wire \u_core/u_regs/_119_ ;
 wire \u_core/u_regs/_120_ ;
 wire \u_core/u_regs/_121_ ;
 wire \u_core/u_regs/_122_ ;
 wire \u_core/u_regs/_123_ ;
 wire \u_core/u_regs/_124_ ;
 wire \u_core/u_regs/_125_ ;
 wire \u_core/u_regs/_126_ ;
 wire \u_core/u_regs/_127_ ;
 wire \u_core/u_data/u_ram/net141 ;
 wire \u_core/net186 ;
 wire \u_core/u_regs/_130_ ;
 wire \u_core/u_data/u_ram/net140 ;
 wire \u_core/u_regs/_132_ ;
 wire \u_core/u_regs/_133_ ;
 wire net188;
 wire \u_core/u_regs/_135_ ;
 wire \u_core/net187 ;
 wire \u_core/u_data/u_ram/net139 ;
 wire \u_core/u_regs/_138_ ;
 wire \u_core/u_regs/net183 ;
 wire \u_core/u_regs/_140_ ;
 wire \u_core/u_regs/_141_ ;
 wire clknet_leaf_11_clk_regs;
 wire clknet_leaf_10_clk_regs;
 wire \u_core/u_regs/_144_ ;
 wire clknet_leaf_13_clk_regs;
 wire \u_core/u_regs/_146_ ;
 wire \u_core/u_regs/_147_ ;
 wire \u_core/u_regs/_148_ ;
 wire \u_core/u_regs/_149_ ;
 wire \u_core/u_regs/_150_ ;
 wire \u_core/u_regs/_151_ ;
 wire \u_core/u_regs/_152_ ;
 wire \u_core/u_regs/_153_ ;
 wire \u_core/u_regs/_154_ ;
 wire \u_core/u_regs/_155_ ;
 wire \u_core/u_regs/_156_ ;
 wire \u_core/u_regs/_157_ ;
 wire \u_core/u_regs/_158_ ;
 wire \u_core/u_regs/_159_ ;
 wire \u_core/u_regs/_160_ ;
 wire \u_core/u_regs/_161_ ;
 wire \u_core/u_regs/_162_ ;
 wire \u_core/u_regs/_163_ ;
 wire \u_core/u_regs/_164_ ;
 wire \u_core/u_regs/_165_ ;
 wire \u_core/u_regs/_166_ ;
 wire \u_core/u_regs/_167_ ;
 wire \u_core/u_regs/_168_ ;
 wire \u_core/u_regs/_169_ ;
 wire \u_core/u_regs/_170_ ;
 wire \u_core/u_regs/_171_ ;
 wire \u_core/u_regs/_172_ ;
 wire \u_core/u_regs/_173_ ;
 wire \u_core/u_regs/_174_ ;
 wire \u_core/u_regs/_175_ ;
 wire clknet_leaf_14_clk_regs;
 wire io_addr_1150;
 wire clknet_leaf_9_clk_regs;
 wire \u_core/u_regs/_179_ ;
 wire \u_core/u_regs/_180_ ;
 wire \u_core/u_regs/_181_ ;
 wire clknet_leaf_22_clk_regs;
 wire io_addr_0143;
 wire \u_core/u_regs/_184_ ;
 wire \u_core/u_regs/_185_ ;
 wire \u_core/u_regs/_186_ ;
 wire clknet_leaf_15_clk_regs;
 wire clknet_leaf_8_clk_regs;
 wire \u_core/u_data/u_ram/net142 ;
 wire \u_core/u_regs/_190_ ;
 wire \u_core/u_regs/_191_ ;
 wire clknet_leaf_23_clk_regs;
 wire \u_core/u_regs/_193_ ;
 wire \u_core/u_regs/_194_ ;
 wire \u_core/u_regs/_195_ ;
 wire \u_core/u_regs/_196_ ;
 wire \u_core/u_regs/_197_ ;
 wire \u_core/u_regs/_198_ ;
 wire \u_core/net184 ;
 wire \u_core/u_regs/_200_ ;
 wire \u_core/u_regs/_201_ ;
 wire \u_core/u_regs/_202_ ;
 wire \u_core/u_regs/_203_ ;
 wire \u_core/u_regs/_204_ ;
 wire \u_core/u_regs/_205_ ;
 wire \u_core/u_regs/_206_ ;
 wire \u_core/u_regs/_207_ ;
 wire \u_core/u_regs/_208_ ;
 wire \u_core/u_regs/_209_ ;
 wire \u_core/u_regs/_210_ ;
 wire \u_core/u_regs/_211_ ;
 wire \u_core/u_regs/_212_ ;
 wire \u_core/u_regs/_213_ ;
 wire \u_core/u_regs/_214_ ;
 wire \u_core/u_regs/_215_ ;
 wire \u_core/u_regs/_216_ ;
 wire \u_core/u_regs/_217_ ;
 wire \u_core/u_regs/_218_ ;
 wire \u_core/u_regs/_219_ ;
 wire \u_core/u_regs/_220_ ;
 wire \u_core/u_regs/_221_ ;
 wire \u_core/u_regs/_222_ ;
 wire \u_core/u_regs/_223_ ;
 wire \u_core/u_regs/_224_ ;
 wire \u_core/u_regs/_225_ ;
 wire \u_core/u_regs/_226_ ;
 wire \u_core/u_regs/_227_ ;
 wire \u_core/u_regs/_228_ ;
 wire \u_core/u_regs/_229_ ;
 wire \u_core/u_regs/_230_ ;
 wire \u_core/u_regs/_231_ ;
 wire \u_core/u_regs/_232_ ;
 wire \u_core/u_regs/_233_ ;
 wire \u_core/u_regs/_234_ ;
 wire \u_core/u_regs/_235_ ;
 wire \u_core/u_regs/_236_ ;
 wire \u_core/u_regs/_237_ ;
 wire \u_core/u_regs/_238_ ;
 wire \u_core/u_regs/_239_ ;
 wire \u_core/u_regs/_240_ ;
 wire \u_core/u_regs/_241_ ;
 wire \u_core/u_regs/_242_ ;
 wire \u_core/u_regs/_243_ ;
 wire \u_core/u_regs/_244_ ;
 wire \u_core/u_regs/_245_ ;
 wire \u_core/u_regs/_246_ ;
 wire \u_core/u_regs/_247_ ;
 wire \u_core/u_regs/_248_ ;
 wire \u_core/u_regs/_249_ ;
 wire \u_core/u_regs/_250_ ;
 wire \u_core/u_regs/_251_ ;
 wire \u_core/u_regs/_252_ ;
 wire \u_core/u_regs/_253_ ;
 wire \u_core/u_regs/_254_ ;
 wire \u_core/u_regs/_255_ ;
 wire \u_core/u_regs/_256_ ;
 wire \u_core/u_regs/_257_ ;
 wire \u_core/u_regs/_258_ ;
 wire \u_core/u_regs/_259_ ;
 wire \u_core/u_regs/_260_ ;
 wire \u_core/u_regs/_261_ ;
 wire \u_core/u_regs/_262_ ;
 wire \u_core/u_regs/_263_ ;
 wire \u_core/u_regs/_264_ ;
 wire \u_core/u_regs/_265_ ;
 wire \u_core/u_regs/_266_ ;
 wire \u_core/u_regs/_267_ ;
 wire \u_core/u_regs/_268_ ;
 wire \u_core/u_regs/_269_ ;
 wire \u_core/u_regs/_270_ ;
 wire \u_core/u_regs/_271_ ;
 wire \u_core/u_data/net167 ;
 wire \u_core/u_regs/_273_ ;
 wire \u_core/u_data/net101 ;
 wire \u_core/u_regs/_275_ ;
 wire \u_core/u_data/net117 ;
 wire \u_core/u_regs/_277_ ;
 wire \u_core/u_regs/_278_ ;
 wire \u_core/u_regs/_279_ ;
 wire \u_core/u_regs/_280_ ;
 wire \u_core/u_data/net168 ;
 wire \u_core/u_regs/_282_ ;
 wire \u_core/u_data/net171 ;
 wire \u_core/u_regs/_284_ ;
 wire \u_core/u_data/net172 ;
 wire \u_core/u_regs/_286_ ;
 wire net190;
 wire \u_core/u_regs/_288_ ;
 wire \u_core/u_data/net192 ;
 wire \u_core/u_regs/_290_ ;
 wire \u_core/u_regs/_291_ ;
 wire \u_core/u_data/net191 ;
 wire \u_core/u_regs/_293_ ;
 wire \u_core/u_regs/_294_ ;
 wire \u_core/u_regs/_295_ ;
 wire \u_core/u_regs/_296_ ;
 wire \u_core/u_regs/_297_ ;
 wire \u_core/u_regs/_298_ ;
 wire \u_core/u_regs/_299_ ;
 wire clknet_1_0__leaf_clk;
 wire \u_core/u_regs/_301_ ;
 wire clknet_0_clk;
 wire \u_core/u_regs/_303_ ;
 wire \u_core/u_regs/_304_ ;
 wire \u_core/u_regs/_305_ ;
 wire clknet_leaf_7_clk_regs;
 wire \u_core/u_regs/_307_ ;
 wire \u_core/u_data/u_ram/net114 ;
 wire \u_core/u_regs/_309_ ;
 wire \u_core/u_regs/_310_ ;
 wire \u_core/u_regs/_311_ ;
 wire \u_core/u_regs/_312_ ;
 wire \u_core/u_regs/_313_ ;
 wire \u_core/u_regs/_314_ ;
 wire \u_core/u_regs/_315_ ;
 wire \u_core/u_regs/_316_ ;
 wire \u_core/u_regs/_317_ ;
 wire \u_core/u_regs/_318_ ;
 wire \u_core/u_regs/_319_ ;
 wire \u_core/u_regs/_320_ ;
 wire \u_core/u_regs/_321_ ;
 wire \u_core/u_regs/_322_ ;
 wire \u_core/u_regs/_323_ ;
 wire \u_core/u_regs/_324_ ;
 wire \u_core/u_regs/_325_ ;
 wire \u_core/u_regs/_326_ ;
 wire \u_core/u_data/u_ram/net124 ;
 wire \u_core/u_regs/_328_ ;
 wire \u_core/u_regs/_329_ ;
 wire \u_core/u_regs/_330_ ;
 wire \u_core/u_regs/_331_ ;
 wire \u_core/u_regs/_332_ ;
 wire \u_core/u_regs/_333_ ;
 wire \u_core/u_regs/_334_ ;
 wire \u_core/u_regs/_335_ ;
 wire \u_core/u_regs/_336_ ;
 wire \u_core/u_regs/_337_ ;
 wire \u_core/u_regs/_338_ ;
 wire \u_core/u_regs/_339_ ;
 wire \u_core/u_regs/_340_ ;
 wire \u_core/u_regs/_341_ ;
 wire \u_core/u_regs/_342_ ;
 wire \u_core/u_regs/_343_ ;
 wire \u_core/u_regs/_344_ ;
 wire \u_core/u_regs/_345_ ;
 wire \u_core/u_regs/_346_ ;
 wire \u_core/u_regs/_347_ ;
 wire \u_core/u_regs/_348_ ;
 wire clknet_0_clk_regs;
 wire \u_core/u_regs/_350_ ;
 wire \u_core/u_regs/_351_ ;
 wire \u_core/u_regs/_352_ ;
 wire \u_core/u_regs/_353_ ;
 wire \u_core/u_regs/_354_ ;
 wire \u_core/u_regs/_355_ ;
 wire \u_core/u_regs/_356_ ;
 wire \u_core/u_regs/_357_ ;
 wire \u_core/u_regs/_358_ ;
 wire \u_core/u_regs/_359_ ;
 wire \u_core/u_regs/_360_ ;
 wire \u_core/net137 ;
 wire \u_core/u_data/u_ram/net112 ;
 wire \u_core/u_data/u_ram/net110 ;
 wire \u_core/u_data/net103 ;
 wire \u_core/net99 ;
 wire \u_core/u_fetch/net100 ;
 wire clknet_1_1__leaf_clk_regs;
 wire delaynet_0_clk;
 wire delaynet_1_clk;
 wire delaynet_2_clk;
 wire delaynet_3_clk;
 wire delaynet_4_clk;
 wire \u_core/u_data/net193 ;
 wire net194;
 wire net195;
 wire [7:0] addr;
 wire [31:0] q;
 wire [7:0] \u_core/alu_result ;
 wire [9:0] \u_core/byte_addr ;
 wire [7:0] \u_core/byte_data ;
 wire [7:0] \u_core/data ;
 wire [8:0] \u_core/fetch_pc ;
 wire [15:0] \u_core/instr ;
 wire [7:0] \u_core/load_data ;
 wire [3:0] \u_core/load_num ;
 wire [15:0] \u_core/pointer ;
 wire [15:0] \u_core/pointer_next ;
 wire [7:0] \u_core/push_data ;
 wire [7:0] \u_core/rd ;
 wire [7:0] \u_core/rr ;
 wire [7:0] \u_core/sreg ;
 wire [7:0] \u_core/sreg_next ;
 wire [8:0] \u_core/target ;
 wire [7:0] \u_core/u_alu/addend ;
 wire [7:0] \u_core/u_alu/carries ;
 wire [7:0] \u_core/u_alu/sum ;
 wire [7:0] \u_core/u_alu/u_add/all_g[0] ;
 wire [6:0] \u_core/u_alu/value ;
 wire [7:0] \u_core/u_alu/x ;
 wire [10:0] \u_core/u_control/irq_before ;
 wire [8:0] \u_core/u_control/offset ;
 wire [8:0] \u_core/u_control/relative ;
 wire [8:0] \u_core/u_control/u_target/all_g[0] ;
 wire [8:0] \u_core/u_control/u_target/carries ;
 wire [3:0] \u_core/u_control/vector ;
 wire [3:0] \u_core/u_data/byte_num ;
 wire [7:0] \u_core/u_data/ram_rdata ;
 wire [15:0] \u_core/u_data/sp ;
 wire [15:0] \u_core/u_data/u_next/all_g[0] ;
 wire [15:0] \u_core/u_data/u_next/carries ;
 wire [7:0] \u_core/u_data/u_ram/mem[0] ;
 wire [7:0] \u_core/u_data/u_ram/mem[10] ;
 wire [7:0] \u_core/u_data/u_ram/mem[11] ;
 wire [7:0] \u_core/u_data/u_ram/mem[12] ;
 wire [7:0] \u_core/u_data/u_ram/mem[13] ;
 wire [7:0] \u_core/u_data/u_ram/mem[14] ;
 wire [7:0] \u_core/u_data/u_ram/mem[15] ;
 wire [7:0] \u_core/u_data/u_ram/mem[16] ;
 wire [7:0] \u_core/u_data/u_ram/mem[17] ;
 wire [7:0] \u_core/u_data/u_ram/mem[18] ;
 wire [7:0] \u_core/u_data/u_ram/mem[19] ;
 wire [7:0] \u_core/u_data/u_ram/mem[1] ;
 wire [7:0] \u_core/u_data/u_ram/mem[20] ;
 wire [7:0] \u_core/u_data/u_ram/mem[21] ;
 wire [7:0] \u_core/u_data/u_ram/mem[22] ;
 wire [7:0] \u_core/u_data/u_ram/mem[23] ;
 wire [7:0] \u_core/u_data/u_ram/mem[24] ;
 wire [7:0] \u_core/u_data/u_ram/mem[25] ;
 wire [7:0] \u_core/u_data/u_ram/mem[26] ;
 wire [7:0] \u_core/u_data/u_ram/mem[27] ;
 wire [7:0] \u_core/u_data/u_ram/mem[28] ;
 wire [7:0] \u_core/u_data/u_ram/mem[29] ;
 wire [7:0] \u_core/u_data/u_ram/mem[2] ;
 wire [7:0] \u_core/u_data/u_ram/mem[30] ;
 wire [7:0] \u_core/u_data/u_ram/mem[31] ;
 wire [7:0] \u_core/u_data/u_ram/mem[3] ;
 wire [7:0] \u_core/u_data/u_ram/mem[4] ;
 wire [7:0] \u_core/u_data/u_ram/mem[5] ;
 wire [7:0] \u_core/u_data/u_ram/mem[6] ;
 wire [7:0] \u_core/u_data/u_ram/mem[7] ;
 wire [7:0] \u_core/u_data/u_ram/mem[8] ;
 wire [7:0] \u_core/u_data/u_ram/mem[9] ;
 wire [1:0] \u_core/u_fetch/byte_lane ;
 wire [7:0] \u_core/u_fetch/nvm_byte ;
 wire [7:0] \u_core/u_regs/regs[0] ;
 wire [7:0] \u_core/u_regs/regs[10] ;
 wire [7:0] \u_core/u_regs/regs[11] ;
 wire [7:0] \u_core/u_regs/regs[12] ;
 wire [7:0] \u_core/u_regs/regs[13] ;
 wire [7:0] \u_core/u_regs/regs[15] ;
 wire [7:0] \u_core/u_regs/regs[1] ;
 wire [7:0] \u_core/u_regs/regs[2] ;
 wire [7:0] \u_core/u_regs/regs[3] ;
 wire [7:0] \u_core/u_regs/regs[4] ;
 wire [7:0] \u_core/u_regs/regs[5] ;
 wire [7:0] \u_core/u_regs/regs[6] ;
 wire [7:0] \u_core/u_regs/regs[7] ;
 wire [7:0] \u_core/u_regs/regs[8] ;
 wire [7:0] \u_core/u_regs/regs[9] ;
 wire [2:0] \u_core/waited ;
 wire [8:0] \u_core/z ;

 gf180mcu_fd_sc_mcu9t5v0__antenna ANTENNA_1 (.I(\u_core/u_regs/regs[4] [0]));
 gf180mcu_fd_sc_mcu9t5v0__antenna ANTENNA_2 (.I(\u_core/u_regs/regs[7] [7]));
 gf180mcu_fd_sc_mcu9t5v0__tieh _074_ (.Z(_000_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _075_ (.Z(_001_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _076_ (.Z(_002_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _077_ (.Z(_003_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _078_ (.Z(_004_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _079_ (.Z(_005_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _080_ (.Z(_006_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _081_ (.Z(_007_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _082_ (.Z(_008_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _083_ (.Z(_009_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _084_ (.Z(_010_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _085_ (.Z(_011_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _086_ (.Z(_012_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _087_ (.Z(_013_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _088_ (.Z(_014_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _089_ (.Z(_015_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _090_ (.Z(_016_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _091_ (.Z(_017_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _092_ (.Z(_018_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _093_ (.Z(_019_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _094_ (.Z(_020_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _095_ (.Z(_021_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _096_ (.Z(_022_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _097_ (.Z(_023_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _098_ (.Z(_024_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _099_ (.Z(_025_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _100_ (.Z(_026_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _101_ (.Z(_027_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _102_ (.Z(_028_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _103_ (.Z(_029_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _104_ (.Z(_030_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _105_ (.Z(_031_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _106_ (.Z(_032_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _107_ (.Z(_033_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _108_ (.Z(_034_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _109_ (.Z(_035_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _110_ (.Z(_036_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _111_ (.Z(_037_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _112_ (.Z(_038_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _113_ (.Z(_039_));
 gf180mcu_fd_sc_mcu9t5v0__tieh _114_ (.Z(_040_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _115_ (.ZN(_041_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _116_ (.ZN(_042_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _117_ (.ZN(_043_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _118_ (.ZN(_044_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _119_ (.ZN(_045_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _120_ (.ZN(_046_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _121_ (.ZN(_047_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _122_ (.ZN(_048_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _123_ (.ZN(_049_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _124_ (.ZN(_050_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _125_ (.ZN(_051_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _126_ (.ZN(_052_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _127_ (.ZN(_053_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _128_ (.ZN(_054_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _129_ (.ZN(_055_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _130_ (.ZN(_056_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _131_ (.ZN(_057_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _132_ (.ZN(_058_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _133_ (.ZN(_059_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _134_ (.ZN(_060_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _135_ (.ZN(_061_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _136_ (.ZN(_062_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _137_ (.ZN(_063_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _138_ (.ZN(_064_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _139_ (.ZN(_065_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _140_ (.ZN(_066_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _141_ (.ZN(_067_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _142_ (.ZN(_068_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _143_ (.ZN(_069_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _144_ (.ZN(_070_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _145_ (.ZN(_071_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _146_ (.ZN(_072_));
 gf180mcu_fd_sc_mcu9t5v0__tiel _147_ (.ZN(_073_));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_0_clk (.I(delaynet_4_clk),
    .Z(clknet_0_clk));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_0_clk_regs (.I(clk_regs),
    .Z(clknet_0_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_1_0__f_clk (.I(clknet_0_clk),
    .Z(clknet_1_0__leaf_clk));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_1_0__f_clk_regs (.I(clknet_0_clk_regs),
    .Z(clknet_1_0__leaf_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_1_1__f_clk_regs (.I(clknet_0_clk_regs),
    .Z(clknet_1_1__leaf_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_0_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_0_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_10_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_10_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_11_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_11_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_12_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_12_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_13_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_13_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_14_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_14_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_15_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_15_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_16_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_16_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_17_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_17_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_18_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_18_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_19_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_19_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_1_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_1_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_20_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_20_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_21_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_21_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_22_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_22_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_23_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_23_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_24_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_24_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_25_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_25_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_26_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_26_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_2_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_2_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_3_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_3_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_4_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_4_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_5_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_5_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_6_clk_regs (.I(clknet_1_0__leaf_clk_regs),
    .Z(clknet_leaf_6_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_7_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_7_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_8_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_8_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_leaf_9_clk_regs (.I(clknet_1_1__leaf_clk_regs),
    .Z(clknet_leaf_9_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkbuf_regs_0_clk (.I(clk),
    .Z(clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_12 clkload0 (.I(clknet_1_0__leaf_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 clkload1 (.I(clknet_leaf_0_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__inv_4 clkload10 (.I(clknet_leaf_26_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 clkload11 (.I(clknet_leaf_7_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 clkload12 (.I(clknet_leaf_8_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 clkload13 (.I(clknet_leaf_9_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 clkload14 (.I(clknet_leaf_10_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 clkload15 (.I(clknet_leaf_11_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 clkload16 (.I(clknet_leaf_12_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__inv_3 clkload17 (.I(clknet_leaf_13_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 clkload18 (.I(clknet_leaf_14_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkload19 (.I(clknet_leaf_15_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 clkload2 (.I(clknet_leaf_1_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkload20 (.I(clknet_leaf_16_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 clkload21 (.I(clknet_leaf_17_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 clkload22 (.I(clknet_leaf_18_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 clkload23 (.I(clknet_leaf_20_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 clkload24 (.I(clknet_leaf_21_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkload25 (.I(clknet_leaf_22_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__inv_3 clkload3 (.I(clknet_leaf_2_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__inv_3 clkload4 (.I(clknet_leaf_4_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__inv_4 clkload5 (.I(clknet_leaf_5_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__inv_4 clkload6 (.I(clknet_leaf_6_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_8 clkload7 (.I(clknet_leaf_23_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__inv_4 clkload8 (.I(clknet_leaf_24_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clkload9 (.I(clknet_leaf_25_clk_regs));
 gf180mcu_fd_sc_mcu9t5v0__buf_8 clone188 (.I(net58),
    .Z(net188));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clone189 (.I(net58),
    .Z(net189));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clone190 (.I(net58),
    .Z(net190));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 clone194 (.I(net45),
    .Z(net194));
 gf180mcu_fd_sc_mcu9t5v0__buf_2 clone195 (.I(net59),
    .Z(net195));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 delaybuf_0_clk (.I(clk),
    .Z(delaynet_0_clk));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 delaybuf_1_clk (.I(delaynet_0_clk),
    .Z(delaynet_1_clk));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 delaybuf_2_clk (.I(delaynet_1_clk),
    .Z(delaynet_2_clk));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 delaybuf_3_clk (.I(delaynet_2_clk),
    .Z(delaynet_3_clk));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 delaybuf_4_clk (.I(delaynet_3_clk),
    .Z(delaynet_4_clk));
 gf180mcu_fd_sc_mcu9t5v0__clkbuf_8 place143 (.I(net45),
    .Z(io_addr_0143));
 gf180mcu_fd_sc_mcu9t5v0__clkbuf_8 place150 (.I(net58),
    .Z(io_addr_1150));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 place151 (.I(net59),
    .Z(io_addr_2151));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 place152 (.I(net61),
    .Z(io_addr_4152));
 sram_256x32 program_memory (.CEN(cen),
    .CLK(clknet_1_0__leaf_clk),
    .GWEN(_040_),
    .A({addr[7],
    addr[6],
    addr[5],
    addr[4],
    addr[3],
    addr[2],
    addr[1],
    addr[0]}),
    .D({_073_,
    _072_,
    _071_,
    _070_,
    _069_,
    _068_,
    _067_,
    _066_,
    _065_,
    _064_,
    _063_,
    _062_,
    _061_,
    _060_,
    _059_,
    _058_,
    _057_,
    _056_,
    _055_,
    _054_,
    _053_,
    _052_,
    _051_,
    _050_,
    _049_,
    _048_,
    _047_,
    _046_,
    _045_,
    _044_,
    _043_,
    _042_}),
    .Q({q[31],
    q[30],
    q[29],
    q[28],
    q[27],
    q[26],
    q[25],
    q[24],
    q[23],
    q[22],
    q[21],
    q[20],
    q[19],
    q[18],
    q[17],
    q[16],
    q[15],
    q[14],
    q[13],
    q[12],
    q[11],
    q[10],
    q[9],
    q[8],
    q[7],
    q[6],
    q[5],
    q[4],
    q[3],
    q[2],
    q[1],
    q[0]}),
    .WEN({_039_,
    _038_,
    _037_,
    _036_,
    _035_,
    _034_,
    _033_,
    _032_,
    _031_,
    _030_,
    _029_,
    _028_,
    _027_,
    _026_,
    _025_,
    _024_,
    _023_,
    _022_,
    _021_,
    _020_,
    _019_,
    _018_,
    _017_,
    _016_,
    _015_,
    _014_,
    _013_,
    _012_,
    _011_,
    _010_,
    _009_,
    _008_}));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_057_  (.I0(\u_core/alu_result [6]),
    .I1(\u_core/load_data [6]),
    .S(\u_core/load ),
    .Z(\u_core/_009_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_058_  (.I0(\u_core/alu_result [5]),
    .I1(\u_core/load_data [5]),
    .S(\u_core/load ),
    .Z(\u_core/_008_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_059_  (.I0(\u_core/alu_result [4]),
    .I1(\u_core/load_data [4]),
    .S(\u_core/load ),
    .Z(\u_core/_007_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_060_  (.I0(\u_core/alu_result [3]),
    .I1(\u_core/load_data [3]),
    .S(\u_core/load ),
    .Z(\u_core/_006_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_061_  (.I0(\u_core/alu_result [2]),
    .I1(\u_core/load_data [2]),
    .S(\u_core/load ),
    .Z(\u_core/_005_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_062_  (.I0(\u_core/alu_result [1]),
    .I1(\u_core/load_data [1]),
    .S(\u_core/load ),
    .Z(\u_core/_004_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_063_  (.I0(\u_core/alu_result [0]),
    .I1(\u_core/load_data [0]),
    .S(\u_core/load ),
    .Z(\u_core/_003_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/_064_  (.A1(\u_core/sreg_write ),
    .A2(\u_core/net129 ),
    .Z(\u_core/_000_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_065_  (.I0(\u_core/alu_result [7]),
    .I1(\u_core/load_data [7]),
    .S(\u_core/load ),
    .Z(\u_core/_010_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/_066_  (.A1(\u_core/net174 ),
    .A2(\u_core/alu_write ),
    .B(\u_core/load ),
    .ZN(\u_core/_056_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_067_  (.I(\u_core/_056_ ),
    .ZN(\u_core/_002_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_068_  (.I(\u_core/instr [14]),
    .ZN(\u_core/_019_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/_069_  (.A1(\u_core/instr [15]),
    .A2(\u_core/instr [12]),
    .A3(\u_core/instr [13]),
    .A4(\u_core/instr [10]),
    .ZN(\u_core/_020_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/_070_  (.A1(\u_core/net174 ),
    .A2(\u_core/_019_ ),
    .A3(\u_core/_020_ ),
    .ZN(\u_core/_021_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/_071_  (.A1(\u_core/instr [9]),
    .A2(\u_core/instr [6]),
    .A3(\u_core/instr [7]),
    .ZN(\u_core/_022_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/_072_  (.A1(\u_core/instr [5]),
    .A2(\u_core/net186 ),
    .A3(\u_core/net187 ),
    .A4(\u_core/instr [8]),
    .ZN(\u_core/_023_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/_073_  (.A1(\u_core/instr [11]),
    .A2(\u_core/net184 ),
    .A3(\u_core/net185 ),
    .A4(\u_core/instr [4]),
    .ZN(\u_core/_024_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/_074_  (.A1(\u_core/_022_ ),
    .A2(\u_core/_023_ ),
    .A3(\u_core/_024_ ),
    .ZN(\u_core/_025_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/_075_  (.A1(\u_core/net174 ),
    .A2(\u_core/alu_known ),
    .Z(\u_core/_026_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/_076_  (.A1(\u_core/flow_done ),
    .A2(\u_core/data_done ),
    .A3(\u_core/_026_ ),
    .ZN(\u_core/_027_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/_077_  (.A1(\u_core/_021_ ),
    .A2(\u_core/_025_ ),
    .B(\u_core/_027_ ),
    .ZN(trace_valid));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/_078_  (.A1(\u_core/data_hold ),
    .A2(\u_core/flow_hold ),
    .Z(\u_core/_001_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_079_  (.I(\u_core/sreg [4]),
    .ZN(\u_core/_028_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/_080_  (.A1(\u_core/net174 ),
    .A2(\u_core/alu_known ),
    .B(\u_core/sreg_write ),
    .ZN(\u_core/_029_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_082_  (.I0(\u_core/sreg_next [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/sreg_write ),
    .Z(\u_core/_031_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/_083_  (.A1(\u_core/_029_ ),
    .A2(\u_core/_031_ ),
    .ZN(\u_core/_032_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_084_  (.I(rst_n),
    .ZN(\u_core/_033_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/_085_  (.A1(\u_core/_028_ ),
    .A2(\u_core/_029_ ),
    .B(\u_core/_032_ ),
    .C(\u_core/_033_ ),
    .ZN(\u_core/_011_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_086_  (.I(\u_core/sreg [3]),
    .ZN(\u_core/_034_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_087_  (.I0(\u_core/sreg_next [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/sreg_write ),
    .Z(\u_core/_035_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/_088_  (.A1(\u_core/_029_ ),
    .A2(\u_core/_035_ ),
    .ZN(\u_core/_036_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/_089_  (.A1(\u_core/_034_ ),
    .A2(\u_core/_029_ ),
    .B(\u_core/_036_ ),
    .C(\u_core/_033_ ),
    .ZN(\u_core/_012_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_090_  (.I(\u_core/sreg [2]),
    .ZN(\u_core/_037_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_091_  (.I0(\u_core/sreg_next [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/sreg_write ),
    .Z(\u_core/_038_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/_092_  (.A1(\u_core/_029_ ),
    .A2(\u_core/_038_ ),
    .ZN(\u_core/_039_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/_093_  (.A1(\u_core/_037_ ),
    .A2(\u_core/_029_ ),
    .B(\u_core/_039_ ),
    .C(\u_core/_033_ ),
    .ZN(\u_core/_013_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_094_  (.I(\u_core/sreg [1]),
    .ZN(\u_core/_040_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_095_  (.I0(\u_core/sreg_next [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/sreg_write ),
    .Z(\u_core/_041_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/_096_  (.A1(\u_core/_029_ ),
    .A2(\u_core/_041_ ),
    .ZN(\u_core/_042_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/_097_  (.A1(\u_core/_040_ ),
    .A2(\u_core/_029_ ),
    .B(\u_core/_042_ ),
    .C(\u_core/_033_ ),
    .ZN(\u_core/_014_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_098_  (.I(\u_core/sreg [0]),
    .ZN(\u_core/_043_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_099_  (.I0(\u_core/sreg_next [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/sreg_write ),
    .Z(\u_core/_044_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/_100_  (.A1(\u_core/_029_ ),
    .A2(\u_core/_044_ ),
    .ZN(\u_core/_045_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/_101_  (.A1(\u_core/_043_ ),
    .A2(\u_core/_029_ ),
    .B(\u_core/_045_ ),
    .C(\u_core/_033_ ),
    .ZN(\u_core/_015_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_102_  (.I(\u_core/sreg [5]),
    .ZN(\u_core/_046_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_103_  (.I0(\u_core/sreg_next [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/sreg_write ),
    .Z(\u_core/_047_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/_104_  (.A1(\u_core/_029_ ),
    .A2(\u_core/_047_ ),
    .ZN(\u_core/_048_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/_105_  (.A1(\u_core/_046_ ),
    .A2(\u_core/_029_ ),
    .B(\u_core/_048_ ),
    .C(\u_core/_033_ ),
    .ZN(\u_core/_016_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_106_  (.I(\u_core/sreg [6]),
    .ZN(\u_core/_049_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_107_  (.I0(\u_core/sreg_next [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/sreg_write ),
    .Z(\u_core/_050_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/_108_  (.A1(\u_core/_029_ ),
    .A2(\u_core/_050_ ),
    .ZN(\u_core/_051_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/_109_  (.A1(\u_core/_049_ ),
    .A2(\u_core/_029_ ),
    .B(\u_core/_051_ ),
    .C(\u_core/_033_ ),
    .ZN(\u_core/_017_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/_110_  (.A1(\u_core/sreg [7]),
    .A2(\u_core/net180 ),
    .A3(\u_core/i_set ),
    .ZN(\u_core/_052_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/_111_  (.I(\u_core/net180 ),
    .ZN(\u_core/_053_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/_112_  (.I0(\u_core/sreg_next [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/sreg_write ),
    .Z(\u_core/_054_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai32_1 \u_core/_113_  (.A1(\u_core/_053_ ),
    .A2(\u_core/_000_ ),
    .A3(\u_core/_026_ ),
    .B1(\u_core/_029_ ),
    .B2(\u_core/_054_ ),
    .ZN(\u_core/_055_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/_114_  (.A1(\u_core/_029_ ),
    .A2(\u_core/_052_ ),
    .B(\u_core/_055_ ),
    .C(\u_core/_033_ ),
    .ZN(\u_core/_018_ ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/_115_  (.D(\u_core/_015_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/sreg [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/_116_  (.D(\u_core/_014_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/sreg [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/_117_  (.D(\u_core/_013_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/sreg [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/_118_  (.D(\u_core/_012_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/sreg [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/_119_  (.D(\u_core/_011_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/sreg [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/_120_  (.D(\u_core/_016_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/sreg [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/_121_  (.D(\u_core/_017_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/sreg [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/_122_  (.D(\u_core/_018_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/sreg [7]));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place119  (.I(io_wdata_2),
    .Z(\u_core/net119 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place120  (.I(io_wdata_3),
    .Z(\u_core/net120 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place121  (.I(io_wdata_4),
    .Z(\u_core/net121 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place122  (.I(io_wdata_6),
    .Z(\u_core/net122 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place129  (.I(io_wdata_7),
    .Z(\u_core/net129 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place134  (.I(io_wdata_1),
    .Z(\u_core/net134 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place135  (.I(io_wdata_5),
    .Z(\u_core/net135 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place137  (.I(net194),
    .Z(\u_core/net137 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place144  (.I(net188),
    .Z(\u_core/net144 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place155  (.I(io_wdata_0),
    .Z(\u_core/net155 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place174  (.I(\u_core/execute ),
    .Z(\u_core/net174 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place180  (.I(\u_core/i_clear ),
    .Z(\u_core/net180 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place184  (.I(\u_core/instr [0]),
    .Z(\u_core/net184 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place185  (.I(\u_core/instr [1]),
    .Z(\u_core/net185 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place186  (.I(\u_core/instr [2]),
    .Z(\u_core/net186 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place187  (.I(\u_core/instr [3]),
    .Z(\u_core/net187 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/place99  (.I(\u_core/jump ),
    .Z(\u_core/net99 ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_263_  (.I(\u_core/net186 ),
    .ZN(\u_core/u_alu/_251_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_264_  (.I(\u_core/net187 ),
    .ZN(\u_core/u_alu/_252_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_265_  (.A1(\u_core/instr [14]),
    .A2(\u_core/instr [13]),
    .ZN(\u_core/u_alu/_253_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_alu/_266_  (.A1(\u_core/u_alu/_251_ ),
    .A2(\u_core/u_alu/_252_ ),
    .A3(\u_core/instr [15]),
    .A4(\u_core/u_alu/_253_ ),
    .Z(\u_core/u_alu/_254_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_267_  (.I(\u_core/net185 ),
    .ZN(\u_core/u_alu/_255_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_268_  (.A1(\u_core/instr [11]),
    .A2(\u_core/instr [9]),
    .ZN(\u_core/u_alu/_256_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_269_  (.A1(\u_core/instr [10]),
    .A2(\u_core/instr [12]),
    .Z(\u_core/u_alu/_257_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_alu/_270_  (.A1(\u_core/net184 ),
    .A2(\u_core/u_alu/_255_ ),
    .A3(\u_core/u_alu/_256_ ),
    .A4(\u_core/u_alu/_257_ ),
    .Z(\u_core/u_alu/_258_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_271_  (.A1(\u_core/u_alu/_254_ ),
    .A2(\u_core/u_alu/_258_ ),
    .ZN(\u_core/u_alu/_259_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_272_  (.A1(\u_core/rd [6]),
    .A2(\u_core/u_alu/_259_ ),
    .Z(\u_core/u_alu/x [6]));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_273_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_alu/_259_ ),
    .Z(\u_core/u_alu/x [5]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_274_  (.I(\u_core/rd [4]),
    .ZN(\u_core/u_alu/_260_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_275_  (.A1(\u_core/u_alu/_254_ ),
    .A2(\u_core/u_alu/_258_ ),
    .Z(\u_core/u_alu/_261_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_277_  (.A1(\u_core/u_alu/_260_ ),
    .A2(\u_core/u_alu/_261_ ),
    .ZN(\u_core/u_alu/x [4]));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_278_  (.A1(\u_core/rd [3]),
    .A2(\u_core/u_alu/_259_ ),
    .Z(\u_core/u_alu/x [3]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_279_  (.I(\u_core/rd [2]),
    .ZN(\u_core/u_alu/_000_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_280_  (.A1(\u_core/u_alu/_000_ ),
    .A2(\u_core/u_alu/_261_ ),
    .ZN(\u_core/u_alu/x [2]));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_281_  (.A1(\u_core/rd [1]),
    .A2(\u_core/u_alu/_259_ ),
    .Z(\u_core/u_alu/x [1]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_282_  (.I(\u_core/rd [0]),
    .ZN(\u_core/u_alu/_001_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_283_  (.A1(\u_core/u_alu/_001_ ),
    .A2(\u_core/u_alu/_261_ ),
    .ZN(\u_core/u_alu/x [0]));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_alu/_284_  (.A1(\u_core/u_alu/_251_ ),
    .A2(\u_core/net187 ),
    .A3(\u_core/u_alu/_256_ ),
    .A4(\u_core/u_alu/_257_ ),
    .ZN(\u_core/u_alu/_002_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_285_  (.I(\u_core/instr [8]),
    .ZN(\u_core/u_alu/_003_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_286_  (.A1(\u_core/net184 ),
    .A2(\u_core/net185 ),
    .ZN(\u_core/u_alu/_004_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_alu/_287_  (.A1(\u_core/instr [15]),
    .A2(\u_core/u_alu/_003_ ),
    .A3(\u_core/u_alu/_253_ ),
    .A4(\u_core/u_alu/_004_ ),
    .ZN(\u_core/u_alu/_005_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/_288_  (.A1(\u_core/u_alu/_002_ ),
    .A2(\u_core/u_alu/_005_ ),
    .Z(\u_core/u_alu/_006_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_289_  (.A1(\u_core/instr [7]),
    .A2(\u_core/u_alu/_006_ ),
    .ZN(\u_core/u_alu/_007_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_290_  (.A1(\u_core/u_alu/_002_ ),
    .A2(\u_core/u_alu/_005_ ),
    .ZN(\u_core/u_alu/_008_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_291_  (.A1(\u_core/instr [6]),
    .A2(\u_core/u_alu/_008_ ),
    .B(\u_core/net186 ),
    .ZN(\u_core/u_alu/_009_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_292_  (.I(\u_core/instr [4]),
    .ZN(\u_core/u_alu/_010_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_293_  (.I(\u_core/net184 ),
    .ZN(\u_core/u_alu/_011_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_alu/_294_  (.A1(\u_core/u_alu/_010_ ),
    .A2(\u_core/u_alu/_002_ ),
    .A3(\u_core/u_alu/_005_ ),
    .B(\u_core/u_alu/_011_ ),
    .ZN(\u_core/u_alu/_012_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_295_  (.A1(\u_core/instr [5]),
    .A2(\u_core/u_alu/_008_ ),
    .B(\u_core/net185 ),
    .ZN(\u_core/u_alu/_013_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_296_  (.A1(\u_core/u_alu/_009_ ),
    .A2(\u_core/u_alu/_012_ ),
    .A3(\u_core/u_alu/_013_ ),
    .ZN(\u_core/u_alu/_014_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_297_  (.I(\u_core/instr [6]),
    .ZN(\u_core/u_alu/_015_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_alu/_298_  (.A1(\u_core/u_alu/_015_ ),
    .A2(\u_core/u_alu/_002_ ),
    .A3(\u_core/u_alu/_005_ ),
    .B(\u_core/u_alu/_251_ ),
    .ZN(\u_core/u_alu/_016_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_299_  (.A1(\u_core/instr [4]),
    .A2(\u_core/u_alu/_008_ ),
    .B(\u_core/net184 ),
    .ZN(\u_core/u_alu/_017_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_300_  (.A1(\u_core/u_alu/_016_ ),
    .A2(\u_core/u_alu/_017_ ),
    .A3(\u_core/u_alu/_013_ ),
    .ZN(\u_core/u_alu/_018_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_301_  (.A1(\u_core/u_alu/_009_ ),
    .A2(\u_core/u_alu/_017_ ),
    .A3(\u_core/u_alu/_013_ ),
    .ZN(\u_core/u_alu/_019_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_302_  (.I(\u_core/instr [5]),
    .ZN(\u_core/u_alu/_020_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_alu/_303_  (.A1(\u_core/u_alu/_020_ ),
    .A2(\u_core/u_alu/_002_ ),
    .A3(\u_core/u_alu/_005_ ),
    .B(\u_core/u_alu/_255_ ),
    .ZN(\u_core/u_alu/_021_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_alu/_304_  (.A1(\u_core/u_alu/_016_ ),
    .A2(\u_core/u_alu/_012_ ),
    .A3(\u_core/u_alu/_021_ ),
    .Z(\u_core/u_alu/_022_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_305_  (.A1(\u_core/rd [7]),
    .A2(\u_core/u_alu/_022_ ),
    .ZN(\u_core/u_alu/_023_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_306_  (.A1(\u_core/u_alu/_001_ ),
    .A2(\u_core/u_alu/_019_ ),
    .B(\u_core/u_alu/_023_ ),
    .ZN(\u_core/u_alu/_024_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_alu/_307_  (.A1(\u_core/rd [6]),
    .A2(\u_core/u_alu/_014_ ),
    .B1(\u_core/u_alu/_018_ ),
    .B2(\u_core/rd [3]),
    .C(\u_core/u_alu/_024_ ),
    .ZN(\u_core/u_alu/_025_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_308_  (.A1(\u_core/u_alu/_016_ ),
    .A2(\u_core/u_alu/_017_ ),
    .A3(\u_core/u_alu/_021_ ),
    .ZN(\u_core/u_alu/_026_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_309_  (.A1(\u_core/u_alu/_009_ ),
    .A2(\u_core/u_alu/_017_ ),
    .A3(\u_core/u_alu/_021_ ),
    .ZN(\u_core/u_alu/_027_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_310_  (.A1(\u_core/u_alu/_016_ ),
    .A2(\u_core/u_alu/_017_ ),
    .A3(\u_core/u_alu/_013_ ),
    .ZN(\u_core/u_alu/_028_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_311_  (.A1(\u_core/u_alu/_009_ ),
    .A2(\u_core/u_alu/_017_ ),
    .A3(\u_core/u_alu/_021_ ),
    .ZN(\u_core/u_alu/_029_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai22_1 \u_core/u_alu/_312_  (.A1(\u_core/u_alu/_260_ ),
    .A2(\u_core/u_alu/_028_ ),
    .B1(\u_core/u_alu/_029_ ),
    .B2(\u_core/u_alu/_000_ ),
    .ZN(\u_core/u_alu/_030_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_alu/_313_  (.A1(\u_core/rd [1]),
    .A2(\u_core/u_alu/_026_ ),
    .B1(\u_core/u_alu/_027_ ),
    .B2(\u_core/rd [5]),
    .C(\u_core/u_alu/_030_ ),
    .ZN(\u_core/u_alu/_031_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_314_  (.I(\u_core/instr [10]),
    .ZN(\u_core/u_alu/_032_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_315_  (.A1(\u_core/u_alu/_032_ ),
    .A2(\u_core/instr [11]),
    .ZN(\u_core/u_alu/_033_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_317_  (.A1(\u_core/instr [14]),
    .A2(\u_core/instr [15]),
    .ZN(\u_core/u_alu/_035_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_318_  (.A1(\u_core/instr [13]),
    .A2(\u_core/instr [12]),
    .ZN(\u_core/u_alu/_036_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_alu/_319_  (.A1(\u_core/net187 ),
    .A2(\u_core/u_alu/_033_ ),
    .A3(\u_core/u_alu/_035_ ),
    .A4(\u_core/u_alu/_036_ ),
    .ZN(\u_core/u_alu/_037_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_320_  (.A1(\u_core/instr [9]),
    .A2(\u_core/u_alu/_037_ ),
    .ZN(\u_core/u_alu/_038_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_321_  (.A1(\u_core/u_alu/_025_ ),
    .A2(\u_core/u_alu/_031_ ),
    .B(\u_core/u_alu/_038_ ),
    .ZN(\u_core/u_alu/_039_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/_322_  (.A1(\u_core/u_alu/_007_ ),
    .A2(\u_core/u_alu/_039_ ),
    .Z(\u_core/u_alu/_040_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_323_  (.I(\u_core/u_alu/_014_ ),
    .ZN(\u_core/u_alu/_041_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_324_  (.A1(\u_core/u_alu/_006_ ),
    .A2(\u_core/u_alu/_041_ ),
    .B(\u_core/u_alu/_038_ ),
    .ZN(\u_core/u_alu/_042_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_325_  (.I0(\u_core/sreg [6]),
    .I1(\u_core/u_alu/_040_ ),
    .S(\u_core/u_alu/_042_ ),
    .Z(\u_core/sreg_next [6]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_326_  (.I(\u_core/sreg [5]),
    .ZN(\u_core/u_alu/_043_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_327_  (.A1(\u_core/instr [14]),
    .A2(\u_core/instr [15]),
    .ZN(\u_core/u_alu/_044_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_328_  (.A1(\u_core/instr [10]),
    .A2(\u_core/instr [11]),
    .A3(\u_core/u_alu/_044_ ),
    .ZN(\u_core/u_alu/_045_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_329_  (.I(\u_core/instr [14]),
    .ZN(\u_core/u_alu/_046_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_330_  (.A1(\u_core/u_alu/_046_ ),
    .A2(\u_core/instr [15]),
    .ZN(\u_core/u_alu/_047_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_331_  (.I(\u_core/instr [11]),
    .ZN(\u_core/u_alu/_048_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_332_  (.A1(\u_core/instr [15]),
    .A2(\u_core/instr [10]),
    .A3(\u_core/u_alu/_048_ ),
    .ZN(\u_core/u_alu/_049_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_alu/_333_  (.A1(\u_core/instr [10]),
    .A2(\u_core/u_alu/_048_ ),
    .A3(\u_core/instr [12]),
    .A4(\u_core/u_alu/_044_ ),
    .Z(\u_core/u_alu/_050_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_334_  (.I(\u_core/instr [13]),
    .ZN(\u_core/u_alu/_051_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_alu/_335_  (.A1(\u_core/u_alu/_047_ ),
    .A2(\u_core/u_alu/_049_ ),
    .A3(\u_core/u_alu/_050_ ),
    .B(\u_core/u_alu/_051_ ),
    .ZN(\u_core/u_alu/_052_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_alu/_336_  (.A1(\u_core/instr [10]),
    .A2(\u_core/u_alu/_048_ ),
    .A3(\u_core/u_alu/_044_ ),
    .Z(\u_core/u_alu/_053_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_337_  (.A1(\u_core/instr [13]),
    .A2(\u_core/instr [12]),
    .ZN(\u_core/u_alu/_054_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_338_  (.A1(\u_core/instr [14]),
    .A2(\u_core/instr [15]),
    .A3(\u_core/u_alu/_036_ ),
    .ZN(\u_core/u_alu/_055_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_339_  (.A1(\u_core/u_alu/_053_ ),
    .A2(\u_core/u_alu/_054_ ),
    .B(\u_core/u_alu/_055_ ),
    .ZN(\u_core/u_alu/_056_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_alu/_340_  (.A1(\u_core/u_alu/_259_ ),
    .A2(\u_core/u_alu/_052_ ),
    .A3(\u_core/u_alu/_056_ ),
    .Z(\u_core/u_alu/_057_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_341_  (.A1(\u_core/instr [13]),
    .A2(\u_core/u_alu/_045_ ),
    .B(\u_core/u_alu/_057_ ),
    .ZN(\u_core/u_alu/_058_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_342_  (.A1(\u_core/u_alu/_008_ ),
    .A2(\u_core/u_alu/_027_ ),
    .B(\u_core/u_alu/_058_ ),
    .ZN(\u_core/u_alu/_059_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_343_  (.A1(\u_core/instr [9]),
    .A2(\u_core/u_alu/_037_ ),
    .B(\u_core/u_alu/_008_ ),
    .ZN(\u_core/u_alu/_060_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_344_  (.A1(\u_core/instr [15]),
    .A2(\u_core/u_alu/_253_ ),
    .ZN(\u_core/u_alu/_061_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_345_  (.A1(\u_core/u_alu/_011_ ),
    .A2(\u_core/net185 ),
    .ZN(\u_core/u_alu/_062_ ));
 gf180mcu_fd_sc_mcu9t5v0__or3_1 \u_core/u_alu/_346_  (.A1(\u_core/u_alu/_061_ ),
    .A2(\u_core/u_alu/_002_ ),
    .A3(\u_core/u_alu/_062_ ),
    .Z(\u_core/u_alu/_063_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_alu/_347_  (.A1(\u_core/u_alu/_259_ ),
    .A2(\u_core/u_alu/_052_ ),
    .A3(\u_core/u_alu/_056_ ),
    .A4(\u_core/u_alu/_063_ ),
    .Z(\u_core/u_alu/_064_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_alu/_349_  (.A1(\u_core/u_alu/carries [4]),
    .A2(\u_core/u_alu/_064_ ),
    .ZN(\u_core/u_alu/_066_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_350_  (.A1(\u_core/u_alu/_060_ ),
    .A2(\u_core/u_alu/_066_ ),
    .B(\u_core/u_alu/_059_ ),
    .ZN(\u_core/u_alu/_067_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_351_  (.A1(\u_core/u_alu/_007_ ),
    .A2(\u_core/u_alu/_039_ ),
    .ZN(\u_core/u_alu/_068_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_352_  (.A1(\u_core/u_alu/_043_ ),
    .A2(\u_core/u_alu/_059_ ),
    .B1(\u_core/u_alu/_067_ ),
    .B2(\u_core/u_alu/_068_ ),
    .ZN(\u_core/sreg_next [5]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_353_  (.A1(\u_core/instr [13]),
    .A2(\u_core/u_alu/_045_ ),
    .ZN(\u_core/u_alu/_069_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_alu/_354_  (.A1(\u_core/net184 ),
    .A2(\u_core/net185 ),
    .A3(\u_core/u_alu/_256_ ),
    .A4(\u_core/u_alu/_257_ ),
    .ZN(\u_core/u_alu/_070_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_alu/_355_  (.A1(\u_core/net186 ),
    .A2(\u_core/net187 ),
    .A3(\u_core/u_alu/_061_ ),
    .A4(\u_core/u_alu/_070_ ),
    .ZN(\u_core/u_alu/_071_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_356_  (.A1(\u_core/u_alu/_069_ ),
    .A2(\u_core/u_alu/_071_ ),
    .ZN(\u_core/u_alu/_072_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_357_  (.A1(\u_core/u_alu/_064_ ),
    .A2(\u_core/u_alu/_072_ ),
    .Z(\u_core/u_alu/_073_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_358_  (.I(\u_core/instr [9]),
    .ZN(\u_core/u_alu/_074_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_359_  (.A1(\u_core/u_alu/_074_ ),
    .A2(\u_core/u_alu/_037_ ),
    .Z(\u_core/u_alu/_075_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_361_  (.A1(\u_core/u_alu/_256_ ),
    .A2(\u_core/u_alu/_257_ ),
    .Z(\u_core/u_alu/_077_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_alu/_362_  (.A1(\u_core/u_alu/_011_ ),
    .A2(\u_core/net185 ),
    .A3(\u_core/u_alu/_254_ ),
    .A4(\u_core/u_alu/_077_ ),
    .Z(\u_core/u_alu/_078_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_alu/_364_  (.A1(\u_core/u_alu/_254_ ),
    .A2(\u_core/u_alu/_077_ ),
    .A3(\u_core/u_alu/_004_ ),
    .Z(\u_core/u_alu/_080_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_365_  (.A1(\u_core/u_alu/_032_ ),
    .A2(\u_core/instr [11]),
    .B(\u_core/instr [14]),
    .ZN(\u_core/u_alu/_081_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_366_  (.I(\u_core/instr [12]),
    .ZN(\u_core/u_alu/_082_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_367_  (.A1(\u_core/instr [13]),
    .A2(\u_core/u_alu/_082_ ),
    .ZN(\u_core/u_alu/_083_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_368_  (.A1(\u_core/instr [14]),
    .A2(\u_core/instr [15]),
    .A3(\u_core/instr [11]),
    .ZN(\u_core/u_alu/_084_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_alu/_369_  (.A1(\u_core/instr [13]),
    .A2(\u_core/instr [10]),
    .A3(\u_core/u_alu/_082_ ),
    .A4(\u_core/u_alu/_084_ ),
    .ZN(\u_core/u_alu/_085_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_alu/_370_  (.A1(\u_core/instr [15]),
    .A2(\u_core/u_alu/_081_ ),
    .A3(\u_core/u_alu/_083_ ),
    .B(\u_core/u_alu/_085_ ),
    .ZN(\u_core/u_alu/_086_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_371_  (.A1(\u_core/instr [13]),
    .A2(\u_core/u_alu/_082_ ),
    .A3(\u_core/u_alu/_084_ ),
    .ZN(\u_core/u_alu/_087_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai32_1 \u_core/u_alu/_372_  (.A1(\u_core/u_alu/_046_ ),
    .A2(\u_core/instr [15]),
    .A3(\u_core/u_alu/_036_ ),
    .B1(\u_core/u_alu/_087_ ),
    .B2(\u_core/instr [10]),
    .ZN(\u_core/u_alu/_088_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_373_  (.A1(\u_core/u_alu/_256_ ),
    .A2(\u_core/u_alu/_257_ ),
    .ZN(\u_core/u_alu/_089_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_alu/_374_  (.A1(\u_core/net186 ),
    .A2(\u_core/u_alu/_252_ ),
    .A3(\u_core/instr [15]),
    .A4(\u_core/u_alu/_253_ ),
    .ZN(\u_core/u_alu/_090_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_375_  (.A1(\u_core/u_alu/_089_ ),
    .A2(\u_core/u_alu/_004_ ),
    .A3(\u_core/u_alu/_090_ ),
    .ZN(\u_core/u_alu/_091_ ));
 gf180mcu_fd_sc_mcu9t5v0__or4_1 \u_core/u_alu/_376_  (.A1(\u_core/u_alu/_080_ ),
    .A2(\u_core/u_alu/_086_ ),
    .A3(\u_core/u_alu/_088_ ),
    .A4(\u_core/u_alu/_091_ ),
    .Z(\u_core/u_alu/_092_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_377_  (.A1(\u_core/rd [7]),
    .A2(\u_core/u_alu/_088_ ),
    .ZN(\u_core/u_alu/_093_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_alu/_378_  (.A1(\u_core/u_alu/_075_ ),
    .A2(\u_core/u_alu/_078_ ),
    .A3(\u_core/u_alu/_092_ ),
    .B(\u_core/u_alu/_093_ ),
    .ZN(\u_core/u_alu/_094_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_alu/_379_  (.A1(\u_core/instr [13]),
    .A2(\u_core/instr [12]),
    .B(\u_core/instr [15]),
    .C(\u_core/instr [14]),
    .ZN(\u_core/u_alu/_095_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_380_  (.I0(\u_core/instr [11]),
    .I1(\u_core/rr [7]),
    .S(\u_core/u_alu/_095_ ),
    .Z(\u_core/u_alu/_096_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_381_  (.A1(\u_core/u_alu/_086_ ),
    .A2(\u_core/u_alu/_096_ ),
    .B(\u_core/u_alu/_080_ ),
    .ZN(\u_core/u_alu/_097_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_alu/_382_  (.A1(\u_core/instr [15]),
    .A2(\u_core/u_alu/_081_ ),
    .A3(\u_core/u_alu/_083_ ),
    .B(\u_core/u_alu/_096_ ),
    .ZN(\u_core/u_alu/_098_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_383_  (.A1(\u_core/rd [7]),
    .A2(\u_core/u_alu/_086_ ),
    .A3(\u_core/u_alu/_098_ ),
    .ZN(\u_core/u_alu/_099_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_384_  (.A1(\u_core/u_alu/_251_ ),
    .A2(\u_core/net187 ),
    .A3(\u_core/u_alu/_061_ ),
    .ZN(\u_core/u_alu/_100_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_385_  (.I(\u_core/rd [7]),
    .ZN(\u_core/u_alu/_101_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_alu/_386_  (.A1(\u_core/net184 ),
    .A2(\u_core/u_alu/_255_ ),
    .A3(\u_core/u_alu/_256_ ),
    .A4(\u_core/u_alu/_257_ ),
    .ZN(\u_core/u_alu/_102_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_387_  (.I(\u_core/sreg [0]),
    .ZN(\u_core/u_alu/_103_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai22_1 \u_core/u_alu/_388_  (.A1(\u_core/u_alu/_101_ ),
    .A2(\u_core/u_alu/_102_ ),
    .B1(\u_core/u_alu/_070_ ),
    .B2(\u_core/u_alu/_103_ ),
    .ZN(\u_core/u_alu/_104_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_389_  (.A1(\u_core/rd [3]),
    .A2(\u_core/u_alu/_078_ ),
    .B1(\u_core/u_alu/_100_ ),
    .B2(\u_core/u_alu/_104_ ),
    .ZN(\u_core/u_alu/_105_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_alu/_390_  (.A1(\u_core/rd [7]),
    .A2(\u_core/u_alu/_097_ ),
    .B(\u_core/u_alu/_099_ ),
    .C(\u_core/u_alu/_105_ ),
    .ZN(\u_core/u_alu/_106_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_391_  (.A1(\u_core/u_alu/_064_ ),
    .A2(\u_core/u_alu/_072_ ),
    .ZN(\u_core/u_alu/_107_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_alu/_392_  (.A1(\u_core/u_alu/_094_ ),
    .A2(\u_core/u_alu/_096_ ),
    .B(\u_core/u_alu/_106_ ),
    .C(\u_core/u_alu/_107_ ),
    .ZN(\u_core/u_alu/_108_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_393_  (.I0(\u_core/rd [7]),
    .I1(\u_core/sreg [6]),
    .S(\u_core/u_alu/_022_ ),
    .Z(\u_core/u_alu/_109_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_394_  (.A1(\u_core/u_alu/_075_ ),
    .A2(\u_core/u_alu/_109_ ),
    .ZN(\u_core/u_alu/_110_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_395_  (.A1(\u_core/u_alu/_108_ ),
    .A2(\u_core/u_alu/_110_ ),
    .ZN(\u_core/u_alu/_111_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_396_  (.A1(\u_core/u_alu/sum [7]),
    .A2(\u_core/u_alu/_073_ ),
    .B(\u_core/u_alu/_111_ ),
    .ZN(\u_core/u_alu/_112_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_397_  (.I(\u_core/u_alu/_112_ ),
    .ZN(\u_core/alu_result [7]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_398_  (.A1(\u_core/u_alu/_101_ ),
    .A2(\u_core/u_alu/_261_ ),
    .ZN(\u_core/u_alu/x [7]));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_399_  (.A1(\u_core/rd [7]),
    .A2(\u_core/u_alu/_261_ ),
    .B(\u_core/u_alu/_096_ ),
    .ZN(\u_core/u_alu/_113_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_alu/_400_  (.A1(\u_core/u_alu/_064_ ),
    .A2(\u_core/u_alu/_113_ ),
    .Z(\u_core/u_alu/addend [7]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_401_  (.A1(\u_core/u_alu/_006_ ),
    .A2(\u_core/u_alu/_038_ ),
    .ZN(\u_core/u_alu/_114_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_402_  (.A1(\u_core/u_alu/x [7]),
    .A2(\u_core/u_alu/addend [7]),
    .Z(\u_core/u_alu/_115_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_403_  (.A1(\u_core/u_alu/x [7]),
    .A2(\u_core/u_alu/addend [7]),
    .ZN(\u_core/u_alu/_116_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_404_  (.I0(\u_core/u_alu/_115_ ),
    .I1(\u_core/u_alu/_116_ ),
    .S(\u_core/alu_result [7]),
    .Z(\u_core/u_alu/_117_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_405_  (.A1(\u_core/u_alu/_057_ ),
    .A2(\u_core/u_alu/_063_ ),
    .ZN(\u_core/u_alu/_118_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_407_  (.A1(\u_core/u_alu/cout ),
    .A2(\u_core/u_alu/_118_ ),
    .B1(\u_core/u_alu/_091_ ),
    .B2(\u_core/u_alu/_001_ ),
    .ZN(\u_core/u_alu/_120_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_408_  (.A1(\u_core/u_alu/cout ),
    .A2(\u_core/u_alu/_072_ ),
    .B(\u_core/u_alu/_120_ ),
    .ZN(\u_core/u_alu/_121_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_alu/_409_  (.A1(\u_core/alu_result [7]),
    .A2(\u_core/u_alu/_121_ ),
    .ZN(\u_core/u_alu/_122_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_410_  (.A1(\u_core/u_alu/_107_ ),
    .A2(\u_core/u_alu/_117_ ),
    .B1(\u_core/u_alu/_122_ ),
    .B2(\u_core/u_alu/_091_ ),
    .ZN(\u_core/u_alu/_123_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_alu/_411_  (.A1(\u_core/u_alu/_112_ ),
    .A2(\u_core/u_alu/_123_ ),
    .ZN(\u_core/u_alu/_124_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_412_  (.A1(\u_core/u_alu/_114_ ),
    .A2(\u_core/u_alu/_124_ ),
    .B(\u_core/u_alu/_068_ ),
    .ZN(\u_core/u_alu/_125_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_413_  (.A1(\u_core/u_alu/_107_ ),
    .A2(\u_core/u_alu/_092_ ),
    .ZN(\u_core/u_alu/_126_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_414_  (.A1(\u_core/u_alu/_006_ ),
    .A2(\u_core/u_alu/_028_ ),
    .B(\u_core/u_alu/_126_ ),
    .ZN(\u_core/u_alu/_127_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_415_  (.I0(\u_core/sreg [4]),
    .I1(\u_core/u_alu/_125_ ),
    .S(\u_core/u_alu/_127_ ),
    .Z(\u_core/sreg_next [4]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_416_  (.I(\u_core/sreg [3]),
    .ZN(\u_core/u_alu/_128_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_alu/_417_  (.A1(\u_core/u_alu/_008_ ),
    .A2(\u_core/u_alu/_018_ ),
    .B(\u_core/u_alu/_107_ ),
    .C(\u_core/u_alu/_092_ ),
    .ZN(\u_core/u_alu/_129_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_418_  (.A1(\u_core/u_alu/_040_ ),
    .A2(\u_core/u_alu/_129_ ),
    .ZN(\u_core/u_alu/_130_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_419_  (.A1(\u_core/u_alu/_128_ ),
    .A2(\u_core/u_alu/_129_ ),
    .B1(\u_core/u_alu/_130_ ),
    .B2(\u_core/u_alu/_123_ ),
    .ZN(\u_core/sreg_next [3]));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_420_  (.A1(\u_core/u_alu/_114_ ),
    .A2(\u_core/u_alu/_112_ ),
    .B(\u_core/u_alu/_068_ ),
    .ZN(\u_core/u_alu/_131_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_421_  (.A1(\u_core/u_alu/_006_ ),
    .A2(\u_core/u_alu/_029_ ),
    .B(\u_core/u_alu/_126_ ),
    .ZN(\u_core/u_alu/_132_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_422_  (.I0(\u_core/sreg [2]),
    .I1(\u_core/u_alu/_131_ ),
    .S(\u_core/u_alu/_132_ ),
    .Z(\u_core/sreg_next [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_424_  (.I0(\u_core/sreg [6]),
    .I1(\u_core/rd [0]),
    .S(\u_core/u_alu/_019_ ),
    .Z(\u_core/u_alu/_134_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_425_  (.I0(\u_core/net184 ),
    .I1(\u_core/rr [0]),
    .S(\u_core/u_alu/_095_ ),
    .Z(\u_core/u_alu/_135_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_426_  (.A1(\u_core/u_alu/_032_ ),
    .A2(\u_core/u_alu/_087_ ),
    .ZN(\u_core/u_alu/_136_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_427_  (.A1(\u_core/instr [15]),
    .A2(\u_core/u_alu/_081_ ),
    .A3(\u_core/u_alu/_083_ ),
    .ZN(\u_core/u_alu/_137_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_428_  (.A1(\u_core/u_alu/_136_ ),
    .A2(\u_core/u_alu/_137_ ),
    .ZN(\u_core/u_alu/_138_ ));
 gf180mcu_fd_sc_mcu9t5v0__or3_1 \u_core/u_alu/_429_  (.A1(\u_core/u_alu/_075_ ),
    .A2(\u_core/u_alu/_078_ ),
    .A3(\u_core/u_alu/_092_ ),
    .Z(\u_core/u_alu/_139_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_430_  (.A1(\u_core/rd [0]),
    .A2(\u_core/u_alu/_138_ ),
    .B(\u_core/u_alu/_139_ ),
    .ZN(\u_core/u_alu/_140_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_431_  (.A1(\u_core/u_alu/_254_ ),
    .A2(\u_core/u_alu/_077_ ),
    .A3(\u_core/u_alu/_004_ ),
    .ZN(\u_core/u_alu/_141_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/_432_  (.A1(\u_core/u_alu/_137_ ),
    .A2(\u_core/u_alu/_088_ ),
    .Z(\u_core/u_alu/_142_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_433_  (.I0(\u_core/u_alu/_086_ ),
    .I1(\u_core/u_alu/_142_ ),
    .S(\u_core/u_alu/_135_ ),
    .Z(\u_core/u_alu/_143_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_434_  (.A1(\u_core/rd [0]),
    .A2(\u_core/u_alu/_143_ ),
    .ZN(\u_core/u_alu/_144_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_435_  (.A1(\u_core/rd [4]),
    .A2(\u_core/u_alu/_078_ ),
    .B1(\u_core/u_alu/_091_ ),
    .B2(\u_core/rd [1]),
    .ZN(\u_core/u_alu/_145_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_alu/_436_  (.A1(\u_core/rd [0]),
    .A2(\u_core/u_alu/_141_ ),
    .B(\u_core/u_alu/_144_ ),
    .C(\u_core/u_alu/_145_ ),
    .ZN(\u_core/u_alu/_146_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_alu/_437_  (.A1(\u_core/u_alu/_075_ ),
    .A2(\u_core/u_alu/_134_ ),
    .B1(\u_core/u_alu/_135_ ),
    .B2(\u_core/u_alu/_140_ ),
    .C(\u_core/u_alu/_146_ ),
    .ZN(\u_core/u_alu/_147_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_438_  (.A1(\u_core/u_alu/sum [0]),
    .A2(\u_core/u_alu/_073_ ),
    .ZN(\u_core/u_alu/_148_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_439_  (.A1(\u_core/u_alu/_073_ ),
    .A2(\u_core/u_alu/_147_ ),
    .B(\u_core/u_alu/_148_ ),
    .ZN(\u_core/alu_result [0]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_440_  (.I(\u_core/u_alu/sum [4]),
    .ZN(\u_core/u_alu/_149_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_441_  (.A1(\u_core/u_alu/_260_ ),
    .A2(\u_core/u_alu/_028_ ),
    .ZN(\u_core/u_alu/_150_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_alu/_442_  (.A1(\u_core/sreg [6]),
    .A2(\u_core/u_alu/_028_ ),
    .B(\u_core/u_alu/_075_ ),
    .C(\u_core/u_alu/_150_ ),
    .ZN(\u_core/u_alu/_151_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_443_  (.A1(\u_core/u_alu/_075_ ),
    .A2(\u_core/u_alu/_078_ ),
    .A3(\u_core/u_alu/_092_ ),
    .ZN(\u_core/u_alu/_152_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_444_  (.I0(\u_core/instr [8]),
    .I1(\u_core/rr [4]),
    .S(\u_core/u_alu/_095_ ),
    .Z(\u_core/u_alu/_153_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_445_  (.A1(\u_core/u_alu/_085_ ),
    .A2(\u_core/u_alu/_153_ ),
    .B(\u_core/rd [4]),
    .ZN(\u_core/u_alu/_154_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_alu/_446_  (.A1(\u_core/u_alu/_088_ ),
    .A2(\u_core/u_alu/_153_ ),
    .B(\u_core/u_alu/_154_ ),
    .C(\u_core/u_alu/_137_ ),
    .ZN(\u_core/u_alu/_155_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_alu/_447_  (.A1(\u_core/u_alu/_086_ ),
    .A2(\u_core/u_alu/_153_ ),
    .B(\u_core/rd [4]),
    .C(\u_core/u_alu/_080_ ),
    .ZN(\u_core/u_alu/_156_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_448_  (.A1(\u_core/rd [0]),
    .A2(\u_core/u_alu/_078_ ),
    .ZN(\u_core/u_alu/_157_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_alu/_449_  (.A1(\u_core/u_alu/_155_ ),
    .A2(\u_core/u_alu/_156_ ),
    .B(\u_core/u_alu/_073_ ),
    .C(\u_core/u_alu/_157_ ),
    .ZN(\u_core/u_alu/_158_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_alu/_450_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_alu/_091_ ),
    .B1(\u_core/u_alu/_152_ ),
    .B2(\u_core/u_alu/_153_ ),
    .C(\u_core/u_alu/_158_ ),
    .ZN(\u_core/u_alu/_159_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_451_  (.A1(\u_core/u_alu/_149_ ),
    .A2(\u_core/u_alu/_107_ ),
    .B1(\u_core/u_alu/_151_ ),
    .B2(\u_core/u_alu/_159_ ),
    .ZN(\u_core/alu_result [4]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_452_  (.A1(\u_core/rd [6]),
    .A2(\u_core/u_alu/_014_ ),
    .ZN(\u_core/u_alu/_160_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_453_  (.A1(\u_core/sreg [6]),
    .A2(\u_core/u_alu/_041_ ),
    .B(\u_core/u_alu/_075_ ),
    .ZN(\u_core/u_alu/_161_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_454_  (.A1(\u_core/rd [6]),
    .A2(\u_core/u_alu/_138_ ),
    .B(\u_core/u_alu/_139_ ),
    .ZN(\u_core/u_alu/_162_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_455_  (.I0(\u_core/instr [10]),
    .I1(\u_core/rr [6]),
    .S(\u_core/u_alu/_095_ ),
    .Z(\u_core/u_alu/_163_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_456_  (.A1(\u_core/u_alu/_162_ ),
    .A2(\u_core/u_alu/_163_ ),
    .ZN(\u_core/u_alu/_164_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_457_  (.I0(\u_core/u_alu/_086_ ),
    .I1(\u_core/u_alu/_142_ ),
    .S(\u_core/u_alu/_163_ ),
    .Z(\u_core/u_alu/_165_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_458_  (.I0(\u_core/u_alu/_080_ ),
    .I1(\u_core/u_alu/_165_ ),
    .S(\u_core/rd [6]),
    .Z(\u_core/u_alu/_166_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_alu/_459_  (.A1(\u_core/rd [2]),
    .A2(\u_core/u_alu/_078_ ),
    .B1(\u_core/u_alu/_091_ ),
    .B2(\u_core/rd [7]),
    .C(\u_core/u_alu/_166_ ),
    .ZN(\u_core/u_alu/_167_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_alu/_460_  (.A1(\u_core/u_alu/_160_ ),
    .A2(\u_core/u_alu/_161_ ),
    .B(\u_core/u_alu/_164_ ),
    .C(\u_core/u_alu/_167_ ),
    .ZN(\u_core/u_alu/_168_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_461_  (.I0(\u_core/u_alu/sum [6]),
    .I1(\u_core/u_alu/_168_ ),
    .S(\u_core/u_alu/_073_ ),
    .Z(\u_core/alu_result [6]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_462_  (.I(\u_core/u_alu/sum [1]),
    .ZN(\u_core/u_alu/_169_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_463_  (.A1(\u_core/u_alu/_141_ ),
    .A2(\u_core/u_alu/_138_ ),
    .B(\u_core/rd [1]),
    .ZN(\u_core/u_alu/_170_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_464_  (.A1(\u_core/rd [1]),
    .A2(\u_core/u_alu/_141_ ),
    .ZN(\u_core/u_alu/_171_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_465_  (.I0(\u_core/net185 ),
    .I1(\u_core/rr [1]),
    .S(\u_core/u_alu/_095_ ),
    .Z(\u_core/u_alu/_172_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai22_1 \u_core/u_alu/_466_  (.A1(\u_core/u_alu/_152_ ),
    .A2(\u_core/u_alu/_170_ ),
    .B1(\u_core/u_alu/_171_ ),
    .B2(\u_core/u_alu/_172_ ),
    .ZN(\u_core/u_alu/_173_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_467_  (.I0(\u_core/rd [1]),
    .I1(\u_core/sreg [6]),
    .S(\u_core/u_alu/_026_ ),
    .Z(\u_core/u_alu/_174_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_468_  (.I0(\u_core/u_alu/_136_ ),
    .I1(\u_core/u_alu/_088_ ),
    .S(\u_core/u_alu/_172_ ),
    .Z(\u_core/u_alu/_175_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_469_  (.A1(\u_core/u_alu/_137_ ),
    .A2(\u_core/u_alu/_175_ ),
    .B(\u_core/rd [1]),
    .ZN(\u_core/u_alu/_176_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_470_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_alu/_078_ ),
    .ZN(\u_core/u_alu/_177_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_471_  (.A1(\u_core/rd [2]),
    .A2(\u_core/u_alu/_091_ ),
    .ZN(\u_core/u_alu/_178_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_472_  (.A1(\u_core/u_alu/_176_ ),
    .A2(\u_core/u_alu/_177_ ),
    .A3(\u_core/u_alu/_178_ ),
    .ZN(\u_core/u_alu/_179_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_alu/_473_  (.A1(\u_core/u_alu/_075_ ),
    .A2(\u_core/u_alu/_174_ ),
    .B(\u_core/u_alu/_179_ ),
    .C(\u_core/u_alu/_107_ ),
    .ZN(\u_core/u_alu/_180_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_474_  (.A1(\u_core/u_alu/_169_ ),
    .A2(\u_core/u_alu/_107_ ),
    .B1(\u_core/u_alu/_173_ ),
    .B2(\u_core/u_alu/_180_ ),
    .ZN(\u_core/alu_result [1]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_475_  (.I0(\u_core/instr [9]),
    .I1(\u_core/rr [5]),
    .S(\u_core/u_alu/_095_ ),
    .Z(\u_core/u_alu/_181_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_476_  (.A1(\u_core/u_alu/_152_ ),
    .A2(\u_core/u_alu/_181_ ),
    .ZN(\u_core/u_alu/_182_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_477_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_alu/_181_ ),
    .ZN(\u_core/u_alu/_183_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_478_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_alu/_181_ ),
    .ZN(\u_core/u_alu/_184_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_479_  (.A1(\u_core/u_alu/_137_ ),
    .A2(\u_core/u_alu/_184_ ),
    .B(\u_core/u_alu/_086_ ),
    .ZN(\u_core/u_alu/_185_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_480_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_alu/_088_ ),
    .A3(\u_core/u_alu/_181_ ),
    .ZN(\u_core/u_alu/_186_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai221_1 \u_core/u_alu/_481_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_alu/_141_ ),
    .B1(\u_core/u_alu/_183_ ),
    .B2(\u_core/u_alu/_185_ ),
    .C(\u_core/u_alu/_186_ ),
    .ZN(\u_core/u_alu/_187_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_alu/_482_  (.A1(\u_core/rd [1]),
    .A2(\u_core/u_alu/_078_ ),
    .B1(\u_core/u_alu/_091_ ),
    .B2(\u_core/rd [6]),
    .C(\u_core/u_alu/_187_ ),
    .ZN(\u_core/u_alu/_188_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_483_  (.A1(\u_core/u_alu/_073_ ),
    .A2(\u_core/u_alu/_182_ ),
    .A3(\u_core/u_alu/_188_ ),
    .ZN(\u_core/u_alu/_189_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_484_  (.I(\u_core/sreg [6]),
    .ZN(\u_core/u_alu/_190_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_485_  (.A1(\u_core/u_alu/_074_ ),
    .A2(\u_core/u_alu/_037_ ),
    .ZN(\u_core/u_alu/_191_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_486_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_alu/_027_ ),
    .ZN(\u_core/u_alu/_192_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_alu/_487_  (.A1(\u_core/u_alu/_190_ ),
    .A2(\u_core/u_alu/_027_ ),
    .B(\u_core/u_alu/_191_ ),
    .C(\u_core/u_alu/_192_ ),
    .ZN(\u_core/u_alu/_193_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai22_1 \u_core/u_alu/_488_  (.A1(\u_core/u_alu/sum [5]),
    .A2(\u_core/u_alu/_073_ ),
    .B1(\u_core/u_alu/_189_ ),
    .B2(\u_core/u_alu/_193_ ),
    .ZN(\u_core/u_alu/_194_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_489_  (.I(\u_core/u_alu/_194_ ),
    .ZN(\u_core/alu_result [5]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/_490_  (.A1(\u_core/u_alu/sum [2]),
    .A2(\u_core/u_alu/_073_ ),
    .Z(\u_core/u_alu/_195_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_491_  (.I0(\u_core/net186 ),
    .I1(\u_core/rr [2]),
    .S(\u_core/u_alu/_095_ ),
    .Z(\u_core/u_alu/_196_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_492_  (.A1(\u_core/u_alu/_152_ ),
    .A2(\u_core/u_alu/_196_ ),
    .ZN(\u_core/u_alu/_197_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_alu/_493_  (.A1(\u_core/u_alu/_016_ ),
    .A2(\u_core/u_alu/_012_ ),
    .A3(\u_core/u_alu/_013_ ),
    .B(\u_core/u_alu/_000_ ),
    .ZN(\u_core/u_alu/_198_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_alu/_494_  (.A1(\u_core/sreg [6]),
    .A2(\u_core/u_alu/_029_ ),
    .B(\u_core/u_alu/_075_ ),
    .C(\u_core/u_alu/_198_ ),
    .ZN(\u_core/u_alu/_199_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/_495_  (.A1(\u_core/rd [2]),
    .A2(\u_core/u_alu/_196_ ),
    .Z(\u_core/u_alu/_200_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_496_  (.A1(\u_core/rd [2]),
    .A2(\u_core/u_alu/_196_ ),
    .ZN(\u_core/u_alu/_201_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_497_  (.A1(\u_core/rd [2]),
    .A2(\u_core/u_alu/_196_ ),
    .ZN(\u_core/u_alu/_202_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_498_  (.A1(\u_core/u_alu/_137_ ),
    .A2(\u_core/u_alu/_202_ ),
    .B(\u_core/u_alu/_086_ ),
    .ZN(\u_core/u_alu/_203_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_499_  (.A1(\u_core/rd [3]),
    .A2(\u_core/u_alu/_091_ ),
    .ZN(\u_core/u_alu/_204_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai221_1 \u_core/u_alu/_500_  (.A1(\u_core/rd [2]),
    .A2(\u_core/u_alu/_141_ ),
    .B1(\u_core/u_alu/_201_ ),
    .B2(\u_core/u_alu/_203_ ),
    .C(\u_core/u_alu/_204_ ),
    .ZN(\u_core/u_alu/_205_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_alu/_501_  (.A1(\u_core/rd [6]),
    .A2(\u_core/u_alu/_078_ ),
    .B1(\u_core/u_alu/_088_ ),
    .B2(\u_core/u_alu/_200_ ),
    .C(\u_core/u_alu/_205_ ),
    .ZN(\u_core/u_alu/_206_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_alu/_502_  (.A1(\u_core/u_alu/_073_ ),
    .A2(\u_core/u_alu/_197_ ),
    .A3(\u_core/u_alu/_199_ ),
    .A4(\u_core/u_alu/_206_ ),
    .ZN(\u_core/u_alu/_207_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_503_  (.A1(\u_core/u_alu/_195_ ),
    .A2(\u_core/u_alu/_207_ ),
    .ZN(\u_core/u_alu/_208_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_504_  (.I(\u_core/u_alu/_208_ ),
    .ZN(\u_core/alu_result [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_505_  (.I0(\u_core/net187 ),
    .I1(\u_core/rr [3]),
    .S(\u_core/u_alu/_095_ ),
    .Z(\u_core/u_alu/_209_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai22_1 \u_core/u_alu/_506_  (.A1(\u_core/u_alu/_018_ ),
    .A2(\u_core/u_alu/_191_ ),
    .B1(\u_core/u_alu/_138_ ),
    .B2(\u_core/u_alu/_209_ ),
    .ZN(\u_core/u_alu/_210_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_507_  (.A1(\u_core/rd [3]),
    .A2(\u_core/u_alu/_210_ ),
    .ZN(\u_core/u_alu/_211_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_508_  (.A1(\u_core/rd [3]),
    .A2(\u_core/u_alu/_142_ ),
    .ZN(\u_core/u_alu/_212_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_509_  (.A1(\u_core/u_alu/_139_ ),
    .A2(\u_core/u_alu/_212_ ),
    .ZN(\u_core/u_alu/_213_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_510_  (.A1(\u_core/u_alu/_209_ ),
    .A2(\u_core/u_alu/_213_ ),
    .ZN(\u_core/u_alu/_214_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_511_  (.A1(\u_core/sreg [6]),
    .A2(\u_core/u_alu/_018_ ),
    .A3(\u_core/u_alu/_075_ ),
    .ZN(\u_core/u_alu/_215_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_512_  (.A1(\u_core/u_alu/_086_ ),
    .A2(\u_core/u_alu/_209_ ),
    .ZN(\u_core/u_alu/_216_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_513_  (.A1(\u_core/u_alu/_141_ ),
    .A2(\u_core/u_alu/_216_ ),
    .B(\u_core/rd [3]),
    .ZN(\u_core/u_alu/_217_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_alu/_514_  (.A1(\u_core/rd [7]),
    .A2(\u_core/u_alu/_078_ ),
    .B1(\u_core/u_alu/_091_ ),
    .B2(\u_core/rd [4]),
    .C(\u_core/u_alu/_217_ ),
    .ZN(\u_core/u_alu/_218_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_alu/_515_  (.A1(\u_core/u_alu/_211_ ),
    .A2(\u_core/u_alu/_214_ ),
    .A3(\u_core/u_alu/_215_ ),
    .A4(\u_core/u_alu/_218_ ),
    .ZN(\u_core/u_alu/_219_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_516_  (.I0(\u_core/u_alu/sum [3]),
    .I1(\u_core/u_alu/_219_ ),
    .S(\u_core/u_alu/_073_ ),
    .Z(\u_core/alu_result [3]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_517_  (.A1(\u_core/u_alu/_008_ ),
    .A2(\u_core/u_alu/_026_ ),
    .ZN(\u_core/u_alu/_220_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_518_  (.A1(\u_core/u_alu/_126_ ),
    .A2(\u_core/u_alu/_220_ ),
    .ZN(\u_core/u_alu/_221_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_519_  (.A1(\u_core/sreg [1]),
    .A2(\u_core/u_alu/_221_ ),
    .ZN(\u_core/u_alu/_222_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_520_  (.A1(\u_core/u_alu/_194_ ),
    .A2(\u_core/u_alu/_208_ ),
    .ZN(\u_core/u_alu/_223_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_alu/_521_  (.A1(\u_core/alu_result [4]),
    .A2(\u_core/alu_result [6]),
    .A3(\u_core/alu_result [1]),
    .A4(\u_core/u_alu/_223_ ),
    .ZN(\u_core/u_alu/_224_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_alu/_522_  (.A1(\u_core/u_alu/_047_ ),
    .A2(\u_core/u_alu/_049_ ),
    .A3(\u_core/u_alu/_053_ ),
    .B(\u_core/u_alu/_054_ ),
    .ZN(\u_core/u_alu/_225_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_523_  (.A1(\u_core/sreg [1]),
    .A2(\u_core/u_alu/_225_ ),
    .ZN(\u_core/u_alu/_226_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_alu/_524_  (.A1(\u_core/alu_result [7]),
    .A2(\u_core/alu_result [0]),
    .A3(\u_core/alu_result [3]),
    .A4(\u_core/u_alu/_226_ ),
    .ZN(\u_core/u_alu/_227_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/_525_  (.I(\u_core/u_alu/_221_ ),
    .ZN(\u_core/u_alu/_228_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_alu/_526_  (.A1(\u_core/u_alu/_224_ ),
    .A2(\u_core/u_alu/_227_ ),
    .B(\u_core/u_alu/_040_ ),
    .C(\u_core/u_alu/_228_ ),
    .ZN(\u_core/u_alu/_229_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_527_  (.A1(\u_core/u_alu/_222_ ),
    .A2(\u_core/u_alu/_229_ ),
    .ZN(\u_core/sreg_next [1]));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_528_  (.A1(\u_core/u_alu/_114_ ),
    .A2(\u_core/u_alu/_121_ ),
    .B(\u_core/u_alu/_068_ ),
    .ZN(\u_core/u_alu/_230_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_529_  (.A1(\u_core/u_alu/_058_ ),
    .A2(\u_core/u_alu/_091_ ),
    .ZN(\u_core/u_alu/_231_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_alu/_530_  (.A1(\u_core/u_alu/_006_ ),
    .A2(\u_core/u_alu/_019_ ),
    .B(\u_core/u_alu/_141_ ),
    .C(\u_core/u_alu/_231_ ),
    .ZN(\u_core/u_alu/_232_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_531_  (.I0(\u_core/sreg [0]),
    .I1(\u_core/u_alu/_230_ ),
    .S(\u_core/u_alu/_232_ ),
    .Z(\u_core/sreg_next [0]));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_532_  (.A1(\u_core/u_alu/_061_ ),
    .A2(\u_core/u_alu/_002_ ),
    .A3(\u_core/u_alu/_062_ ),
    .ZN(\u_core/u_alu/_233_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_alu/_533_  (.A1(\u_core/u_alu/_261_ ),
    .A2(\u_core/u_alu/_233_ ),
    .A3(\u_core/u_alu/_071_ ),
    .ZN(\u_core/u_alu/_234_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_534_  (.A1(\u_core/rd [6]),
    .A2(\u_core/u_alu/_261_ ),
    .B1(\u_core/u_alu/_163_ ),
    .B2(\u_core/u_alu/_234_ ),
    .ZN(\u_core/u_alu/_235_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_alu/_535_  (.A1(\u_core/u_alu/_118_ ),
    .A2(\u_core/u_alu/_235_ ),
    .ZN(\u_core/u_alu/addend [6]));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_536_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_alu/_261_ ),
    .B(\u_core/u_alu/_181_ ),
    .ZN(\u_core/u_alu/_236_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_alu/_537_  (.A1(\u_core/u_alu/_064_ ),
    .A2(\u_core/u_alu/_236_ ),
    .Z(\u_core/u_alu/addend [5]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_538_  (.A1(\u_core/rd [4]),
    .A2(\u_core/u_alu/_261_ ),
    .B1(\u_core/u_alu/_153_ ),
    .B2(\u_core/u_alu/_234_ ),
    .ZN(\u_core/u_alu/_237_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_alu/_539_  (.A1(\u_core/u_alu/_118_ ),
    .A2(\u_core/u_alu/_237_ ),
    .ZN(\u_core/u_alu/addend [4]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_540_  (.A1(\u_core/rd [3]),
    .A2(\u_core/u_alu/_261_ ),
    .B1(\u_core/u_alu/_209_ ),
    .B2(\u_core/u_alu/_234_ ),
    .ZN(\u_core/u_alu/_238_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_alu/_541_  (.A1(\u_core/u_alu/_118_ ),
    .A2(\u_core/u_alu/_238_ ),
    .ZN(\u_core/u_alu/addend [3]));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_542_  (.A1(\u_core/rd [2]),
    .A2(\u_core/u_alu/_261_ ),
    .B(\u_core/u_alu/_196_ ),
    .ZN(\u_core/u_alu/_239_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_alu/_543_  (.A1(\u_core/u_alu/_064_ ),
    .A2(\u_core/u_alu/_239_ ),
    .Z(\u_core/u_alu/addend [2]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_alu/_544_  (.A1(\u_core/rd [1]),
    .A2(\u_core/u_alu/_261_ ),
    .B1(\u_core/u_alu/_172_ ),
    .B2(\u_core/u_alu/_234_ ),
    .ZN(\u_core/u_alu/_240_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_alu/_545_  (.A1(\u_core/u_alu/_118_ ),
    .A2(\u_core/u_alu/_240_ ),
    .ZN(\u_core/u_alu/addend [1]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_546_  (.A1(\u_core/u_alu/_233_ ),
    .A2(\u_core/u_alu/_071_ ),
    .ZN(\u_core/u_alu/_241_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/_547_  (.A1(\u_core/rd [0]),
    .A2(\u_core/u_alu/_259_ ),
    .B(\u_core/u_alu/_135_ ),
    .ZN(\u_core/u_alu/_242_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_548_  (.A1(\u_core/u_alu/_241_ ),
    .A2(\u_core/u_alu/_242_ ),
    .ZN(\u_core/u_alu/_243_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_alu/_549_  (.A1(\u_core/u_alu/_064_ ),
    .A2(\u_core/u_alu/_243_ ),
    .ZN(\u_core/u_alu/addend [0]));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_550_  (.A1(\u_core/u_alu/_035_ ),
    .A2(\u_core/u_alu/_045_ ),
    .B(\u_core/u_alu/_083_ ),
    .ZN(\u_core/u_alu/_244_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/_551_  (.A1(\u_core/u_alu/_139_ ),
    .A2(\u_core/u_alu/_244_ ),
    .ZN(\u_core/u_alu/_245_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_552_  (.A1(\u_core/u_alu/_060_ ),
    .A2(\u_core/u_alu/_073_ ),
    .A3(\u_core/u_alu/_245_ ),
    .ZN(\u_core/alu_known ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_553_  (.A1(\u_core/u_alu/_046_ ),
    .A2(\u_core/u_alu/_048_ ),
    .B(\u_core/instr [15]),
    .ZN(\u_core/u_alu/_246_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_554_  (.A1(\u_core/u_alu/_051_ ),
    .A2(\u_core/u_alu/_246_ ),
    .ZN(\u_core/u_alu/_247_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_alu/_555_  (.A1(\u_core/u_alu/_234_ ),
    .A2(\u_core/u_alu/_245_ ),
    .A3(\u_core/u_alu/_247_ ),
    .ZN(\u_core/alu_write ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_556_  (.A1(\u_core/u_alu/_008_ ),
    .A2(\u_core/u_alu/_022_ ),
    .ZN(\u_core/u_alu/_248_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_alu/_557_  (.I0(\u_core/u_alu/_040_ ),
    .I1(\u_core/sreg [7]),
    .S(\u_core/u_alu/_248_ ),
    .Z(\u_core/sreg_next [7]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/_558_  (.A1(\u_core/instr [12]),
    .A2(\u_core/u_alu/_069_ ),
    .ZN(\u_core/u_alu/_249_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/_559_  (.A1(\u_core/u_alu/_225_ ),
    .A2(\u_core/u_alu/_249_ ),
    .B(\u_core/u_alu/_103_ ),
    .ZN(\u_core/u_alu/_250_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_alu/_560_  (.A1(\u_core/u_alu/_064_ ),
    .A2(\u_core/u_alu/_250_ ),
    .ZN(\u_core/u_alu/carries [0]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/u_add/_24_  (.A1(\u_core/u_alu/x [0]),
    .A2(\u_core/u_alu/addend [0]),
    .Z(\u_core/u_alu/u_add/_00_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/u_add/_25_  (.A1(\u_core/u_alu/x [0]),
    .A2(\u_core/u_alu/addend [0]),
    .Z(\u_core/u_alu/u_add/_01_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/u_add/_26_  (.A1(\u_core/u_alu/carries [0]),
    .A2(\u_core/u_alu/u_add/_00_ ),
    .B(\u_core/u_alu/u_add/_01_ ),
    .ZN(\u_core/u_alu/u_add/_02_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/u_add/_27_  (.I(\u_core/u_alu/u_add/_02_ ),
    .ZN(\u_core/u_alu/carries [1]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/u_add/_28_  (.A1(\u_core/u_alu/x [1]),
    .A2(\u_core/u_alu/addend [1]),
    .Z(\u_core/u_alu/u_add/_03_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/u_add/_29_  (.A1(\u_core/u_alu/x [1]),
    .A2(\u_core/u_alu/addend [1]),
    .Z(\u_core/u_alu/u_add/_04_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/u_add/_30_  (.A1(\u_core/u_alu/carries [1]),
    .A2(\u_core/u_alu/u_add/_03_ ),
    .B(\u_core/u_alu/u_add/_04_ ),
    .ZN(\u_core/u_alu/u_add/_05_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/u_add/_31_  (.I(\u_core/u_alu/u_add/_05_ ),
    .ZN(\u_core/u_alu/carries [2]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/u_add/_32_  (.A1(\u_core/u_alu/x [2]),
    .A2(\u_core/u_alu/addend [2]),
    .Z(\u_core/u_alu/u_add/_06_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/u_add/_33_  (.A1(\u_core/u_alu/x [2]),
    .A2(\u_core/u_alu/addend [2]),
    .Z(\u_core/u_alu/u_add/_07_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/u_add/_34_  (.A1(\u_core/u_alu/carries [2]),
    .A2(\u_core/u_alu/u_add/_06_ ),
    .B(\u_core/u_alu/u_add/_07_ ),
    .ZN(\u_core/u_alu/u_add/_08_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/u_add/_35_  (.I(\u_core/u_alu/u_add/_08_ ),
    .ZN(\u_core/u_alu/carries [3]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/u_add/_36_  (.A1(\u_core/u_alu/x [3]),
    .A2(\u_core/u_alu/addend [3]),
    .Z(\u_core/u_alu/u_add/_09_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/u_add/_37_  (.A1(\u_core/u_alu/x [3]),
    .A2(\u_core/u_alu/addend [3]),
    .Z(\u_core/u_alu/u_add/_10_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/u_add/_38_  (.A1(\u_core/u_alu/carries [3]),
    .A2(\u_core/u_alu/u_add/_09_ ),
    .B(\u_core/u_alu/u_add/_10_ ),
    .ZN(\u_core/u_alu/u_add/_11_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/u_add/_39_  (.I(\u_core/u_alu/u_add/_11_ ),
    .ZN(\u_core/u_alu/carries [4]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/u_add/_40_  (.A1(\u_core/u_alu/x [4]),
    .A2(\u_core/u_alu/addend [4]),
    .Z(\u_core/u_alu/u_add/_12_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/u_add/_41_  (.A1(\u_core/u_alu/x [4]),
    .A2(\u_core/u_alu/addend [4]),
    .Z(\u_core/u_alu/u_add/_13_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/u_add/_42_  (.A1(\u_core/u_alu/carries [4]),
    .A2(\u_core/u_alu/u_add/_12_ ),
    .B(\u_core/u_alu/u_add/_13_ ),
    .ZN(\u_core/u_alu/u_add/_14_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/u_add/_43_  (.I(\u_core/u_alu/u_add/_14_ ),
    .ZN(\u_core/u_alu/carries [5]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/u_add/_44_  (.A1(\u_core/u_alu/x [5]),
    .A2(\u_core/u_alu/addend [5]),
    .ZN(\u_core/u_alu/u_add/_15_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/u_add/_45_  (.A1(\u_core/u_alu/x [5]),
    .A2(\u_core/u_alu/addend [5]),
    .ZN(\u_core/u_alu/u_add/_16_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/u_add/_46_  (.A1(\u_core/u_alu/u_add/_14_ ),
    .A2(\u_core/u_alu/u_add/_15_ ),
    .B(\u_core/u_alu/u_add/_16_ ),
    .ZN(\u_core/u_alu/carries [6]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/u_add/_47_  (.A1(\u_core/u_alu/x [6]),
    .A2(\u_core/u_alu/addend [6]),
    .ZN(\u_core/u_alu/u_add/_17_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_alu/u_add/_48_  (.A1(\u_core/u_alu/x [6]),
    .A2(\u_core/u_alu/addend [6]),
    .Z(\u_core/u_alu/u_add/_18_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/u_add/_49_  (.A1(\u_core/u_alu/u_add/_17_ ),
    .A2(\u_core/u_alu/u_add/_18_ ),
    .Z(\u_core/u_alu/u_add/_19_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_alu/u_add/_50_  (.A1(\u_core/u_alu/carries [6]),
    .A2(\u_core/u_alu/u_add/_19_ ),
    .Z(\u_core/u_alu/sum [6]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_alu/u_add/_51_  (.A1(\u_core/u_alu/x [5]),
    .A2(\u_core/u_alu/addend [5]),
    .A3(\u_core/u_alu/u_add/_14_ ),
    .ZN(\u_core/u_alu/sum [5]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_alu/u_add/_52_  (.A1(\u_core/u_alu/x [4]),
    .A2(\u_core/u_alu/addend [4]),
    .A3(\u_core/u_alu/u_add/_11_ ),
    .ZN(\u_core/u_alu/sum [4]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_alu/u_add/_53_  (.A1(\u_core/u_alu/x [3]),
    .A2(\u_core/u_alu/addend [3]),
    .A3(\u_core/u_alu/u_add/_08_ ),
    .ZN(\u_core/u_alu/sum [3]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_alu/u_add/_54_  (.A1(\u_core/u_alu/x [2]),
    .A2(\u_core/u_alu/addend [2]),
    .A3(\u_core/u_alu/u_add/_05_ ),
    .ZN(\u_core/u_alu/sum [2]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_alu/u_add/_55_  (.A1(\u_core/u_alu/x [1]),
    .A2(\u_core/u_alu/addend [1]),
    .A3(\u_core/u_alu/u_add/_02_ ),
    .ZN(\u_core/u_alu/sum [1]));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_alu/u_add/_56_  (.A1(\u_core/u_alu/x [0]),
    .A2(\u_core/u_alu/addend [0]),
    .A3(\u_core/u_alu/carries [0]),
    .Z(\u_core/u_alu/sum [0]));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_alu/u_add/_57_  (.A1(\u_core/u_alu/x [6]),
    .A2(\u_core/u_alu/addend [6]),
    .Z(\u_core/u_alu/u_add/_20_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_alu/u_add/_58_  (.A1(\u_core/u_alu/carries [6]),
    .A2(\u_core/u_alu/u_add/_18_ ),
    .B(\u_core/u_alu/u_add/_20_ ),
    .ZN(\u_core/u_alu/u_add/_21_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_alu/u_add/_59_  (.I(\u_core/u_alu/u_add/_21_ ),
    .ZN(\u_core/u_alu/carries [7]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_alu/u_add/_60_  (.A1(\u_core/u_alu/x [7]),
    .A2(\u_core/u_alu/addend [7]),
    .ZN(\u_core/u_alu/u_add/_22_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_alu/u_add/_61_  (.A1(\u_core/u_alu/x [7]),
    .A2(\u_core/u_alu/addend [7]),
    .ZN(\u_core/u_alu/u_add/_23_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_alu/u_add/_62_  (.A1(\u_core/u_alu/u_add/_21_ ),
    .A2(\u_core/u_alu/u_add/_22_ ),
    .B(\u_core/u_alu/u_add/_23_ ),
    .ZN(\u_core/u_alu/cout ));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_alu/u_add/_63_  (.A1(\u_core/u_alu/x [7]),
    .A2(\u_core/u_alu/addend [7]),
    .A3(\u_core/u_alu/u_add/_21_ ),
    .ZN(\u_core/u_alu/sum [7]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_230_  (.A1(irq[8]),
    .A2(\u_core/u_control/irq_before [8]),
    .ZN(\u_core/u_control/_018_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_4 \u_core/u_control/_231_  (.A1(irq[2]),
    .A2(\u_core/u_control/irq_before [2]),
    .B1(irq[1]),
    .B2(\u_core/u_control/irq_before [1]),
    .C1(irq[3]),
    .C2(\u_core/u_control/irq_before [3]),
    .ZN(\u_core/u_control/_019_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_232_  (.A1(irq[4]),
    .A2(\u_core/u_control/irq_before [4]),
    .ZN(\u_core/u_control/_020_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_233_  (.A1(irq[5]),
    .A2(\u_core/u_control/irq_before [5]),
    .ZN(\u_core/u_control/_021_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_234_  (.A1(irq[6]),
    .A2(\u_core/u_control/irq_before [6]),
    .ZN(\u_core/u_control/_022_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_2 \u_core/u_control/_235_  (.A1(\u_core/u_control/_019_ ),
    .A2(\u_core/u_control/_020_ ),
    .A3(\u_core/u_control/_021_ ),
    .A4(\u_core/u_control/_022_ ),
    .Z(\u_core/u_control/_023_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_236_  (.A1(irq[7]),
    .A2(\u_core/u_control/irq_before [7]),
    .ZN(\u_core/u_control/_024_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_2 \u_core/u_control/_237_  (.A1(\u_core/u_control/_018_ ),
    .A2(\u_core/u_control/_023_ ),
    .A3(\u_core/u_control/_024_ ),
    .Z(\u_core/u_control/_025_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/_238_  (.A1(irq[9]),
    .A2(\u_core/u_control/irq_before [9]),
    .B1(irq[10]),
    .B2(\u_core/u_control/irq_before [10]),
    .ZN(\u_core/u_control/_026_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_239_  (.A1(\u_core/u_control/one_more ),
    .A2(\u_core/waited [0]),
    .ZN(\u_core/u_control/_027_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_240_  (.A1(\u_core/waited [1]),
    .A2(\u_core/waited [2]),
    .ZN(\u_core/u_control/_028_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_241_  (.I(\u_core/instr_valid ),
    .ZN(\u_core/u_control/_029_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_242_  (.A1(\u_core/u_control/_029_ ),
    .A2(_041_),
    .ZN(\u_core/u_control/_030_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_243_  (.A1(\u_core/sreg [7]),
    .A2(\u_core/u_control/_027_ ),
    .A3(\u_core/u_control/_028_ ),
    .A4(\u_core/u_control/_030_ ),
    .ZN(\u_core/u_control/_031_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_244_  (.A1(\u_core/u_control/_025_ ),
    .A2(\u_core/u_control/_026_ ),
    .B(\u_core/u_control/_031_ ),
    .ZN(\u_core/i_clear ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/_245_  (.A1(\u_core/u_control/entering ),
    .A2(\u_core/net180 ),
    .Z(\u_core/u_control/_032_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_247_  (.I(\u_core/instr [10]),
    .ZN(\u_core/u_control/_034_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_248_  (.A1(\u_core/instr [13]),
    .A2(\u_core/instr [14]),
    .ZN(\u_core/u_control/_035_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_249_  (.A1(\u_core/instr [15]),
    .A2(\u_core/instr [12]),
    .A3(\u_core/u_control/_035_ ),
    .ZN(\u_core/u_control/_036_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/_250_  (.A1(\u_core/u_control/_034_ ),
    .A2(\u_core/u_control/_036_ ),
    .Z(\u_core/u_control/_037_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_252_  (.I0(\u_core/z [4]),
    .I1(\u_core/u_control/relative [4]),
    .S(\u_core/u_control/_037_ ),
    .Z(\u_core/u_control/_039_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_253_  (.A1(\u_core/instr [8]),
    .A2(\u_core/instr [15]),
    .A3(\u_core/u_control/_035_ ),
    .ZN(\u_core/u_control/_040_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/_254_  (.A1(\u_core/u_control/_034_ ),
    .A2(\u_core/instr [9]),
    .Z(\u_core/u_control/_041_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_255_  (.I(\u_core/instr [11]),
    .ZN(\u_core/u_control/_042_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_256_  (.A1(\u_core/instr [12]),
    .A2(\u_core/u_control/_042_ ),
    .ZN(\u_core/u_control/_043_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_257_  (.A1(\u_core/u_control/_040_ ),
    .A2(\u_core/u_control/_041_ ),
    .A3(\u_core/u_control/_043_ ),
    .ZN(\u_core/u_control/_044_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_258_  (.A1(\u_core/instr [7]),
    .A2(\u_core/instr [6]),
    .ZN(\u_core/u_control/_045_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_259_  (.I(\u_core/instr [3]),
    .ZN(\u_core/u_control/_046_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/_260_  (.A1(\u_core/instr [0]),
    .A2(\u_core/instr [1]),
    .Z(\u_core/u_control/_047_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_control/_261_  (.A1(\u_core/u_control/_046_ ),
    .A2(\u_core/instr [2]),
    .A3(\u_core/instr [5]),
    .A4(\u_core/u_control/_047_ ),
    .ZN(\u_core/u_control/_048_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_control/_262_  (.A1(\u_core/u_control/_044_ ),
    .A2(\u_core/u_control/_045_ ),
    .A3(\u_core/u_control/_048_ ),
    .Z(\u_core/u_control/_049_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_263_  (.A1(\u_core/u_control/_039_ ),
    .A2(\u_core/u_control/_049_ ),
    .ZN(\u_core/u_control/_050_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_264_  (.A1(\u_core/u_control/_044_ ),
    .A2(\u_core/u_control/_045_ ),
    .A3(\u_core/u_control/_048_ ),
    .ZN(\u_core/u_control/_051_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_266_  (.A1(\u_core/data [4]),
    .A2(\u_core/u_control/_051_ ),
    .ZN(\u_core/u_control/_053_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_267_  (.A1(\u_core/u_control/_032_ ),
    .A2(\u_core/u_control/_050_ ),
    .A3(\u_core/u_control/_053_ ),
    .ZN(\u_core/target [4]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_268_  (.I0(\u_core/z [3]),
    .I1(\u_core/u_control/relative [3]),
    .S(\u_core/u_control/_037_ ),
    .Z(\u_core/u_control/_054_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_269_  (.I0(\u_core/data [3]),
    .I1(\u_core/u_control/_054_ ),
    .S(\u_core/u_control/_051_ ),
    .Z(\u_core/u_control/_055_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_270_  (.A1(\u_core/u_control/entering ),
    .A2(\u_core/i_clear ),
    .ZN(\u_core/u_control/_056_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_271_  (.I0(\u_core/u_control/vector [3]),
    .I1(\u_core/u_control/_055_ ),
    .S(\u_core/u_control/net176 ),
    .Z(\u_core/target [3]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_272_  (.I0(\u_core/z [2]),
    .I1(\u_core/u_control/relative [2]),
    .S(\u_core/u_control/_037_ ),
    .Z(\u_core/u_control/_057_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_273_  (.I0(\u_core/data [2]),
    .I1(\u_core/u_control/_057_ ),
    .S(\u_core/u_control/_051_ ),
    .Z(\u_core/u_control/_058_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_274_  (.I0(\u_core/u_control/vector [2]),
    .I1(\u_core/u_control/_058_ ),
    .S(\u_core/u_control/net176 ),
    .Z(\u_core/target [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_275_  (.I0(\u_core/z [1]),
    .I1(\u_core/u_control/relative [1]),
    .S(\u_core/u_control/_037_ ),
    .Z(\u_core/u_control/_059_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_276_  (.I0(\u_core/data [1]),
    .I1(\u_core/u_control/_059_ ),
    .S(\u_core/u_control/_051_ ),
    .Z(\u_core/u_control/_060_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_277_  (.I0(\u_core/u_control/vector [1]),
    .I1(\u_core/u_control/_060_ ),
    .S(\u_core/u_control/net176 ),
    .Z(\u_core/target [1]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_278_  (.I0(\u_core/z [0]),
    .I1(\u_core/u_control/relative [0]),
    .S(\u_core/u_control/_037_ ),
    .Z(\u_core/u_control/_061_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_279_  (.I0(\u_core/data [0]),
    .I1(\u_core/u_control/_061_ ),
    .S(\u_core/u_control/_051_ ),
    .Z(\u_core/u_control/_062_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_280_  (.I0(\u_core/u_control/vector [0]),
    .I1(\u_core/u_control/_062_ ),
    .S(\u_core/u_control/net176 ),
    .Z(\u_core/target [0]));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_281_  (.A1(\u_core/instr [13]),
    .A2(\u_core/instr [14]),
    .A3(\u_core/instr [15]),
    .ZN(\u_core/u_control/_063_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_282_  (.A1(\u_core/u_control/_043_ ),
    .A2(\u_core/u_control/_063_ ),
    .ZN(\u_core/u_control/_064_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_283_  (.A1(\u_core/instr [9]),
    .A2(\u_core/u_control/_064_ ),
    .ZN(\u_core/u_control/_065_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_284_  (.A1(\u_core/instr [14]),
    .A2(\u_core/instr [15]),
    .ZN(\u_core/u_control/_066_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_285_  (.A1(\u_core/instr [13]),
    .A2(\u_core/u_control/_066_ ),
    .ZN(\u_core/u_control/_067_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_287_  (.A1(\u_core/instr [7]),
    .A2(\u_core/u_control/_067_ ),
    .ZN(\u_core/u_control/_069_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_288_  (.A1(\u_core/u_control/_065_ ),
    .A2(\u_core/u_control/_069_ ),
    .ZN(\u_core/u_control/offset [7]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_289_  (.A1(\u_core/instr [6]),
    .A2(\u_core/u_control/_067_ ),
    .ZN(\u_core/u_control/_070_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_290_  (.A1(\u_core/u_control/_065_ ),
    .A2(\u_core/u_control/_070_ ),
    .ZN(\u_core/u_control/offset [6]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/_291_  (.A1(\u_core/instr [8]),
    .A2(\u_core/u_control/_064_ ),
    .B1(\u_core/u_control/_067_ ),
    .B2(\u_core/instr [5]),
    .ZN(\u_core/u_control/_071_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_292_  (.I(\u_core/u_control/_071_ ),
    .ZN(\u_core/u_control/offset [5]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/_293_  (.A1(\u_core/instr [7]),
    .A2(\u_core/u_control/_064_ ),
    .B1(\u_core/u_control/_067_ ),
    .B2(\u_core/instr [4]),
    .ZN(\u_core/u_control/_072_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_294_  (.I(\u_core/u_control/_072_ ),
    .ZN(\u_core/u_control/offset [4]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/_295_  (.A1(\u_core/instr [6]),
    .A2(\u_core/u_control/_064_ ),
    .B1(\u_core/u_control/_067_ ),
    .B2(\u_core/net187 ),
    .ZN(\u_core/u_control/_073_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_296_  (.I(\u_core/u_control/_073_ ),
    .ZN(\u_core/u_control/offset [3]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/_297_  (.A1(\u_core/instr [5]),
    .A2(\u_core/u_control/_064_ ),
    .B1(\u_core/u_control/_067_ ),
    .B2(\u_core/instr [2]),
    .ZN(\u_core/u_control/_074_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_298_  (.I(\u_core/u_control/_074_ ),
    .ZN(\u_core/u_control/offset [2]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/_299_  (.A1(\u_core/instr [4]),
    .A2(\u_core/u_control/_064_ ),
    .B1(\u_core/u_control/_067_ ),
    .B2(\u_core/instr [1]),
    .ZN(\u_core/u_control/_075_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_300_  (.I(\u_core/u_control/_075_ ),
    .ZN(\u_core/u_control/offset [1]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_301_  (.I(\u_core/instr [0]),
    .ZN(\u_core/u_control/_076_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/_302_  (.A1(\u_core/u_control/_046_ ),
    .A2(\u_core/u_control/_064_ ),
    .B1(\u_core/u_control/_067_ ),
    .B2(\u_core/u_control/_076_ ),
    .ZN(\u_core/u_control/offset [0]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_303_  (.I0(\u_core/z [5]),
    .I1(\u_core/u_control/relative [5]),
    .S(\u_core/u_control/_037_ ),
    .Z(\u_core/u_control/_077_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_304_  (.A1(\u_core/u_control/_049_ ),
    .A2(\u_core/u_control/_077_ ),
    .ZN(\u_core/u_control/_078_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_305_  (.A1(\u_core/data [5]),
    .A2(\u_core/u_control/_051_ ),
    .ZN(\u_core/u_control/_079_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_306_  (.A1(\u_core/u_control/_032_ ),
    .A2(\u_core/u_control/_078_ ),
    .A3(\u_core/u_control/_079_ ),
    .ZN(\u_core/target [5]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_307_  (.I0(\u_core/z [7]),
    .I1(\u_core/u_control/relative [7]),
    .S(\u_core/u_control/_037_ ),
    .Z(\u_core/u_control/_080_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_308_  (.A1(\u_core/u_control/_049_ ),
    .A2(\u_core/u_control/_080_ ),
    .ZN(\u_core/u_control/_081_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_309_  (.A1(\u_core/data [7]),
    .A2(\u_core/u_control/_051_ ),
    .ZN(\u_core/u_control/_082_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_310_  (.A1(\u_core/u_control/_032_ ),
    .A2(\u_core/u_control/_081_ ),
    .A3(\u_core/u_control/_082_ ),
    .ZN(\u_core/target [7]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_311_  (.A1(trace_pc_6),
    .A2(\u_core/u_control/_032_ ),
    .ZN(\u_core/u_control/_083_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_313_  (.A1(\u_core/fetch_pc [6]),
    .A2(\u_core/u_control/net176 ),
    .ZN(\u_core/u_control/_085_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_314_  (.I(\u_core/waited [1]),
    .ZN(\u_core/u_control/_086_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_315_  (.A1(\u_core/u_control/_086_ ),
    .A2(\u_core/waited [2]),
    .A3(\u_core/waited [0]),
    .ZN(\u_core/u_control/_087_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_316_  (.A1(\u_core/u_control/_032_ ),
    .A2(\u_core/u_control/_087_ ),
    .ZN(\u_core/u_control/_088_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_317_  (.A1(\u_core/waited [0]),
    .A2(\u_core/u_control/_028_ ),
    .Z(\u_core/u_control/_089_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_318_  (.A1(\u_core/u_control/net176 ),
    .A2(\u_core/u_control/_089_ ),
    .ZN(\u_core/u_control/_090_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_319_  (.A1(\u_core/u_control/_088_ ),
    .A2(\u_core/u_control/_090_ ),
    .ZN(\u_core/u_control/_091_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_320_  (.A1(\u_core/u_control/_083_ ),
    .A2(\u_core/u_control/_085_ ),
    .B(\u_core/u_control/_091_ ),
    .ZN(\u_core/push_data [6]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_321_  (.A1(trace_pc_5),
    .A2(\u_core/u_control/_032_ ),
    .ZN(\u_core/u_control/_092_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_322_  (.A1(\u_core/fetch_pc [5]),
    .A2(\u_core/u_control/net176 ),
    .ZN(\u_core/u_control/_093_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_323_  (.A1(\u_core/u_control/_092_ ),
    .A2(\u_core/u_control/_093_ ),
    .B(\u_core/u_control/_091_ ),
    .ZN(\u_core/push_data [5]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_324_  (.A1(trace_pc_4),
    .A2(\u_core/u_control/_032_ ),
    .ZN(\u_core/u_control/_094_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_325_  (.A1(\u_core/fetch_pc [4]),
    .A2(\u_core/u_control/net176 ),
    .ZN(\u_core/u_control/_095_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_326_  (.A1(\u_core/u_control/_094_ ),
    .A2(\u_core/u_control/_095_ ),
    .B(\u_core/u_control/_091_ ),
    .ZN(\u_core/push_data [4]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_327_  (.A1(trace_pc_3),
    .A2(\u_core/u_control/_032_ ),
    .ZN(\u_core/u_control/_096_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_328_  (.A1(\u_core/fetch_pc [3]),
    .A2(\u_core/u_control/net176 ),
    .ZN(\u_core/u_control/_097_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_329_  (.A1(\u_core/u_control/_096_ ),
    .A2(\u_core/u_control/_097_ ),
    .B(\u_core/u_control/_091_ ),
    .ZN(\u_core/push_data [3]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_330_  (.A1(trace_pc_2),
    .A2(\u_core/u_control/_032_ ),
    .ZN(\u_core/u_control/_098_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_331_  (.A1(\u_core/fetch_pc [2]),
    .A2(\u_core/u_control/net176 ),
    .ZN(\u_core/u_control/_099_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_332_  (.A1(\u_core/u_control/_098_ ),
    .A2(\u_core/u_control/_099_ ),
    .B(\u_core/u_control/_091_ ),
    .ZN(\u_core/push_data [2]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_333_  (.A1(trace_pc_1),
    .A2(\u_core/u_control/_032_ ),
    .ZN(\u_core/u_control/_100_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_334_  (.A1(\u_core/fetch_pc [1]),
    .A2(\u_core/u_control/net176 ),
    .ZN(\u_core/u_control/_101_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_335_  (.A1(\u_core/u_control/_100_ ),
    .A2(\u_core/u_control/_101_ ),
    .B(\u_core/u_control/_091_ ),
    .ZN(\u_core/push_data [1]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_336_  (.I(\u_core/fetch_pc [8]),
    .ZN(\u_core/u_control/_102_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_337_  (.A1(\u_core/u_control/_102_ ),
    .A2(\u_core/u_control/_091_ ),
    .ZN(\u_core/u_control/_103_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_control/_338_  (.A1(\u_core/fetch_pc [0]),
    .A2(\u_core/u_control/_089_ ),
    .B(\u_core/u_control/_103_ ),
    .C(\u_core/u_control/net176 ),
    .ZN(\u_core/u_control/_104_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_339_  (.I0(trace_pc_0),
    .I1(trace_pc_8),
    .S(\u_core/u_control/_091_ ),
    .Z(\u_core/u_control/_105_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_340_  (.A1(\u_core/u_control/_032_ ),
    .A2(\u_core/u_control/_105_ ),
    .ZN(\u_core/u_control/_106_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_341_  (.A1(\u_core/u_control/_104_ ),
    .A2(\u_core/u_control/_106_ ),
    .ZN(\u_core/push_data [0]));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_343_  (.A1(irq[9]),
    .A2(\u_core/u_control/irq_before [9]),
    .A3(\u_core/u_control/_025_ ),
    .ZN(\u_core/u_control/_108_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_344_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_108_ ),
    .ZN(irq_ack_9));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_345_  (.A1(\u_core/u_control/_023_ ),
    .A2(\u_core/u_control/_024_ ),
    .ZN(\u_core/u_control/_109_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_346_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_018_ ),
    .A3(\u_core/u_control/_109_ ),
    .ZN(irq_ack_8));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_347_  (.A1(irq[7]),
    .A2(\u_core/u_control/irq_before [7]),
    .A3(\u_core/u_control/_023_ ),
    .ZN(\u_core/u_control/_110_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_348_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_110_ ),
    .ZN(irq_ack_7));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_349_  (.A1(\u_core/u_control/_019_ ),
    .A2(\u_core/u_control/_020_ ),
    .Z(\u_core/u_control/_111_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_350_  (.A1(irq[6]),
    .A2(\u_core/u_control/irq_before [6]),
    .A3(\u_core/u_control/_111_ ),
    .A4(\u_core/u_control/_021_ ),
    .ZN(\u_core/u_control/_112_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_351_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_112_ ),
    .ZN(irq_ack_6));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_352_  (.A1(irq[5]),
    .A2(\u_core/u_control/irq_before [5]),
    .A3(\u_core/u_control/_111_ ),
    .ZN(\u_core/u_control/_113_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_353_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_113_ ),
    .ZN(irq_ack_5));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_354_  (.A1(irq[4]),
    .A2(\u_core/u_control/irq_before [4]),
    .A3(\u_core/u_control/_019_ ),
    .ZN(\u_core/u_control/_114_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_355_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_114_ ),
    .ZN(irq_ack_4));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_356_  (.A1(irq[2]),
    .A2(\u_core/u_control/irq_before [2]),
    .ZN(\u_core/u_control/_115_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_357_  (.A1(irq[1]),
    .A2(\u_core/u_control/irq_before [1]),
    .ZN(\u_core/u_control/_116_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_358_  (.A1(irq[3]),
    .A2(\u_core/u_control/irq_before [3]),
    .A3(\u_core/u_control/_115_ ),
    .A4(\u_core/u_control/_116_ ),
    .ZN(\u_core/u_control/_117_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_359_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_117_ ),
    .ZN(irq_ack_3));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_360_  (.A1(irq[2]),
    .A2(\u_core/u_control/irq_before [2]),
    .A3(\u_core/u_control/_116_ ),
    .ZN(\u_core/u_control/_118_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_361_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_118_ ),
    .ZN(irq_ack_2));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_362_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_116_ ),
    .ZN(irq_ack_1));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_363_  (.I0(\u_core/z [6]),
    .I1(\u_core/u_control/relative [6]),
    .S(\u_core/u_control/_037_ ),
    .Z(\u_core/u_control/_119_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_364_  (.A1(\u_core/u_control/_049_ ),
    .A2(\u_core/u_control/_119_ ),
    .ZN(\u_core/u_control/_120_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_365_  (.A1(\u_core/data [6]),
    .A2(\u_core/u_control/_051_ ),
    .ZN(\u_core/u_control/_121_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_366_  (.A1(\u_core/u_control/_032_ ),
    .A2(\u_core/u_control/_120_ ),
    .A3(\u_core/u_control/_121_ ),
    .ZN(\u_core/target [6]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_4 \u_core/u_control/_367_  (.A1(\u_core/u_control/_030_ ),
    .A2(\u_core/u_control/net177 ),
    .ZN(\u_core/u_control/_122_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_3 \u_core/u_control/_368_  (.I(\u_core/u_control/_122_ ),
    .ZN(\u_core/execute ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_369_  (.A1(\u_core/instr [8]),
    .A2(\u_core/u_control/_067_ ),
    .ZN(\u_core/u_control/_123_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_370_  (.A1(\u_core/u_control/_065_ ),
    .A2(\u_core/u_control/_123_ ),
    .ZN(\u_core/u_control/offset [8]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_371_  (.I(\u_core/u_control/_088_ ),
    .ZN(\u_core/u_control/_124_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_372_  (.A1(\u_core/instr [12]),
    .A2(\u_core/instr [11]),
    .ZN(\u_core/u_control/_125_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_373_  (.A1(\u_core/instr [8]),
    .A2(\u_core/instr [15]),
    .A3(\u_core/u_control/_034_ ),
    .A4(\u_core/u_control/_035_ ),
    .ZN(\u_core/u_control/_126_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_374_  (.A1(\u_core/u_control/_125_ ),
    .A2(\u_core/u_control/_126_ ),
    .ZN(\u_core/u_control/_127_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_control/_375_  (.A1(\u_core/u_control/_034_ ),
    .A2(\u_core/net187 ),
    .A3(\u_core/u_control/_063_ ),
    .A4(\u_core/u_control/_125_ ),
    .ZN(\u_core/u_control/_128_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/_376_  (.A1(\u_core/u_control/_127_ ),
    .A2(\u_core/u_control/_128_ ),
    .Z(\u_core/u_control/_129_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_2 \u_core/u_control/_377_  (.I0(\u_core/rd [2]),
    .I1(\u_core/rd [3]),
    .I2(\u_core/data [2]),
    .I3(\u_core/data [3]),
    .S0(\u_core/instr [0]),
    .S1(\u_core/u_control/_127_ ),
    .Z(\u_core/u_control/_130_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_378_  (.I0(\u_core/rd [1]),
    .I1(\u_core/data [1]),
    .S(\u_core/u_control/_127_ ),
    .Z(\u_core/u_control/_131_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_379_  (.A1(\u_core/u_control/_076_ ),
    .A2(\u_core/instr [1]),
    .ZN(\u_core/u_control/_132_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_380_  (.A1(\u_core/u_control/_125_ ),
    .A2(\u_core/data [0]),
    .A3(\u_core/u_control/_126_ ),
    .ZN(\u_core/u_control/_133_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_381_  (.A1(\u_core/instr [12]),
    .A2(\u_core/instr [11]),
    .Z(\u_core/u_control/_134_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_control/_382_  (.A1(\u_core/instr [8]),
    .A2(\u_core/instr [15]),
    .A3(\u_core/u_control/_034_ ),
    .A4(\u_core/u_control/_035_ ),
    .Z(\u_core/u_control/_135_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_383_  (.A1(\u_core/u_control/_134_ ),
    .A2(\u_core/u_control/_135_ ),
    .B(\u_core/rd [0]),
    .ZN(\u_core/u_control/_136_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_384_  (.I(\u_core/net186 ),
    .ZN(\u_core/u_control/_137_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_control/_385_  (.A1(\u_core/u_control/_047_ ),
    .A2(\u_core/u_control/_133_ ),
    .A3(\u_core/u_control/_136_ ),
    .B(\u_core/u_control/_137_ ),
    .ZN(\u_core/u_control/_138_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_2 \u_core/u_control/_386_  (.A1(\u_core/u_control/_130_ ),
    .A2(\u_core/instr [1]),
    .B1(\u_core/u_control/_131_ ),
    .B2(\u_core/u_control/_132_ ),
    .C(\u_core/u_control/_138_ ),
    .ZN(\u_core/u_control/_139_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_2 \u_core/u_control/_387_  (.I0(\u_core/rd [6]),
    .I1(\u_core/rd [7]),
    .I2(\u_core/data [6]),
    .I3(\u_core/data [7]),
    .S0(\u_core/instr [0]),
    .S1(\u_core/u_control/_127_ ),
    .Z(\u_core/u_control/_140_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_2 \u_core/u_control/_388_  (.I0(\u_core/rd [5]),
    .I1(\u_core/data [5]),
    .S(\u_core/u_control/_127_ ),
    .Z(\u_core/u_control/_141_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_2 \u_core/u_control/_389_  (.A1(\u_core/u_control/_125_ ),
    .A2(\u_core/data [4]),
    .A3(\u_core/u_control/_126_ ),
    .ZN(\u_core/u_control/_142_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_390_  (.A1(\u_core/u_control/_134_ ),
    .A2(\u_core/u_control/_135_ ),
    .B(\u_core/rd [4]),
    .ZN(\u_core/u_control/_143_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_control/_391_  (.A1(\u_core/u_control/_047_ ),
    .A2(\u_core/u_control/_142_ ),
    .A3(\u_core/u_control/_143_ ),
    .B(\u_core/instr [2]),
    .ZN(\u_core/u_control/_144_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_2 \u_core/u_control/_392_  (.A1(\u_core/instr [1]),
    .A2(\u_core/u_control/_140_ ),
    .B1(\u_core/u_control/_141_ ),
    .B2(\u_core/u_control/_132_ ),
    .C(\u_core/u_control/_144_ ),
    .ZN(\u_core/u_control/_145_ ));
 gf180mcu_fd_sc_mcu9t5v0__or3_2 \u_core/u_control/_393_  (.A1(\u_core/instr [9]),
    .A2(\u_core/u_control/_139_ ),
    .A3(\u_core/u_control/_145_ ),
    .Z(\u_core/u_control/_146_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_control/_394_  (.A1(\u_core/u_control/_145_ ),
    .A2(\u_core/u_control/_139_ ),
    .B(\u_core/instr [9]),
    .ZN(\u_core/u_control/_147_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_395_  (.A1(\u_core/u_control/_129_ ),
    .A2(\u_core/u_control/_146_ ),
    .A3(\u_core/u_control/_147_ ),
    .ZN(\u_core/u_control/_148_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_396_  (.A1(\u_core/instr [15]),
    .A2(\u_core/u_control/_043_ ),
    .ZN(\u_core/u_control/_149_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_397_  (.A1(\u_core/u_control/_034_ ),
    .A2(\u_core/u_control/_035_ ),
    .A3(\u_core/u_control/_149_ ),
    .ZN(\u_core/u_control/_150_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_398_  (.A1(\u_core/u_control/_064_ ),
    .A2(\u_core/u_control/_127_ ),
    .A3(\u_core/u_control/_128_ ),
    .ZN(\u_core/u_control/_151_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_399_  (.I(\u_core/instr [6]),
    .ZN(\u_core/u_control/_152_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_400_  (.A1(\u_core/instr [7]),
    .A2(\u_core/u_control/_152_ ),
    .A3(\u_core/u_control/_044_ ),
    .A4(\u_core/u_control/_048_ ),
    .ZN(\u_core/u_control/_153_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_401_  (.A1(\u_core/u_control/_150_ ),
    .A2(\u_core/u_control/_151_ ),
    .A3(\u_core/u_control/_153_ ),
    .ZN(\u_core/u_control/_154_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_402_  (.A1(\u_core/net184 ),
    .A2(\u_core/net185 ),
    .ZN(\u_core/u_control/_155_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_403_  (.A1(\u_core/net187 ),
    .A2(\u_core/u_control/_137_ ),
    .A3(\u_core/instr [5]),
    .A4(\u_core/u_control/_155_ ),
    .ZN(\u_core/u_control/_156_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_404_  (.A1(\u_core/instr [7]),
    .A2(\u_core/u_control/_044_ ),
    .ZN(\u_core/u_control/_157_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_control/_405_  (.A1(\u_core/instr [6]),
    .A2(\u_core/instr [4]),
    .A3(\u_core/u_control/_156_ ),
    .A4(\u_core/u_control/_157_ ),
    .ZN(\u_core/u_control/_158_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_406_  (.A1(\u_core/u_control/_154_ ),
    .A2(\u_core/u_control/_158_ ),
    .ZN(\u_core/u_control/_159_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_407_  (.I0(\u_core/sreg [2]),
    .I1(\u_core/sreg [3]),
    .S(\u_core/net184 ),
    .Z(\u_core/u_control/_160_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_408_  (.A1(\u_core/net185 ),
    .A2(\u_core/u_control/_160_ ),
    .ZN(\u_core/u_control/_161_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_control/_409_  (.A1(\u_core/sreg [0]),
    .A2(\u_core/u_control/_155_ ),
    .B1(\u_core/u_control/_132_ ),
    .B2(\u_core/sreg [1]),
    .C(\u_core/net186 ),
    .ZN(\u_core/u_control/_162_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_410_  (.A1(\u_core/sreg [4]),
    .A2(\u_core/u_control/_155_ ),
    .ZN(\u_core/u_control/_163_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_411_  (.I0(\u_core/sreg [6]),
    .I1(\u_core/sreg [7]),
    .S(\u_core/net184 ),
    .Z(\u_core/u_control/_164_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_control/_412_  (.A1(\u_core/sreg [5]),
    .A2(\u_core/u_control/_132_ ),
    .B1(\u_core/u_control/_164_ ),
    .B2(\u_core/net185 ),
    .C(\u_core/u_control/_137_ ),
    .ZN(\u_core/u_control/_165_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/_413_  (.A1(\u_core/u_control/_161_ ),
    .A2(\u_core/u_control/_162_ ),
    .B1(\u_core/u_control/_163_ ),
    .B2(\u_core/u_control/_165_ ),
    .ZN(\u_core/u_control/_166_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_control/_414_  (.A1(\u_core/instr [10]),
    .A2(\u_core/u_control/_166_ ),
    .B(\u_core/u_control/_064_ ),
    .ZN(\u_core/u_control/_167_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_415_  (.A1(\u_core/instr [10]),
    .A2(\u_core/u_control/_166_ ),
    .B(\u_core/u_control/_167_ ),
    .ZN(\u_core/u_control/_168_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_control/_416_  (.A1(\u_core/rr [2]),
    .A2(\u_core/rd [2]),
    .Z(\u_core/u_control/_169_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_control/_417_  (.A1(\u_core/rd [0]),
    .A2(\u_core/rr [0]),
    .Z(\u_core/u_control/_170_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_control/_418_  (.A1(\u_core/rd [3]),
    .A2(\u_core/rr [3]),
    .Z(\u_core/u_control/_171_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_control/_419_  (.A1(\u_core/rd [7]),
    .A2(\u_core/rr [7]),
    .Z(\u_core/u_control/_172_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_control/_420_  (.A1(\u_core/rd [1]),
    .A2(\u_core/rr [1]),
    .Z(\u_core/u_control/_173_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_control/_421_  (.A1(\u_core/rd [6]),
    .A2(\u_core/rr [6]),
    .Z(\u_core/u_control/_174_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_control/_422_  (.A1(\u_core/u_control/_171_ ),
    .A2(\u_core/u_control/_172_ ),
    .A3(\u_core/u_control/_173_ ),
    .A4(\u_core/u_control/_174_ ),
    .ZN(\u_core/u_control/_175_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_control/_423_  (.A1(\u_core/rd [4]),
    .A2(\u_core/rr [4]),
    .ZN(\u_core/u_control/_176_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_control/_424_  (.A1(\u_core/rd [5]),
    .A2(\u_core/rr [5]),
    .ZN(\u_core/u_control/_177_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_425_  (.A1(\u_core/u_control/_175_ ),
    .A2(\u_core/u_control/_176_ ),
    .A3(\u_core/u_control/_177_ ),
    .ZN(\u_core/u_control/_178_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_control/_426_  (.A1(\u_core/u_control/_150_ ),
    .A2(\u_core/u_control/_169_ ),
    .A3(\u_core/u_control/_170_ ),
    .A4(\u_core/u_control/_178_ ),
    .ZN(\u_core/u_control/_179_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_427_  (.A1(\u_core/u_control/_159_ ),
    .A2(\u_core/u_control/_168_ ),
    .A3(\u_core/u_control/_179_ ),
    .ZN(\u_core/u_control/_180_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_control/_428_  (.A1(\u_core/u_control/_046_ ),
    .A2(\u_core/instr [2]),
    .A3(\u_core/instr [5]),
    .A4(\u_core/instr [4]),
    .ZN(\u_core/u_control/_181_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_429_  (.A1(\u_core/u_control/_045_ ),
    .A2(\u_core/u_control/_181_ ),
    .A3(\u_core/u_control/_132_ ),
    .ZN(\u_core/u_control/_182_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_control/_430_  (.A1(\u_core/instr [11]),
    .A2(\u_core/u_control/_036_ ),
    .A3(\u_core/u_control/_041_ ),
    .A4(\u_core/u_control/_182_ ),
    .ZN(\u_core/u_control/_183_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/_431_  (.A1(\u_core/instr [12]),
    .A2(\u_core/u_control/_067_ ),
    .B1(\u_core/u_control/_183_ ),
    .B2(\u_core/instr [8]),
    .ZN(\u_core/u_control/_184_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_control/_432_  (.A1(\u_core/waited [0]),
    .A2(\u_core/u_control/_184_ ),
    .Z(\u_core/u_control/_185_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_433_  (.A1(\u_core/waited [1]),
    .A2(\u_core/u_control/_051_ ),
    .B(\u_core/waited [2]),
    .ZN(\u_core/u_control/_186_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_control/_434_  (.A1(\u_core/waited [1]),
    .A2(\u_core/u_control/_051_ ),
    .B(\u_core/u_control/_185_ ),
    .C(\u_core/u_control/_186_ ),
    .ZN(\u_core/u_control/_187_ ));
 gf180mcu_fd_sc_mcu9t5v0__or4_1 \u_core/u_control/_435_  (.A1(\u_core/u_control/_049_ ),
    .A2(\u_core/u_control/_067_ ),
    .A3(\u_core/u_control/_154_ ),
    .A4(\u_core/u_control/_158_ ),
    .Z(\u_core/u_control/_188_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_436_  (.A1(\u_core/instr [11]),
    .A2(\u_core/u_control/_041_ ),
    .ZN(\u_core/u_control/_189_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_437_  (.A1(\u_core/instr [5]),
    .A2(\u_core/instr [7]),
    .A3(\u_core/instr [6]),
    .ZN(\u_core/u_control/_190_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_438_  (.A1(\u_core/u_control/_046_ ),
    .A2(\u_core/net186 ),
    .A3(\u_core/instr [4]),
    .ZN(\u_core/u_control/_191_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_439_  (.A1(\u_core/u_control/_189_ ),
    .A2(\u_core/u_control/_132_ ),
    .A3(\u_core/u_control/_190_ ),
    .A4(\u_core/u_control/_191_ ),
    .ZN(\u_core/u_control/_192_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_440_  (.A1(\u_core/u_control/_036_ ),
    .A2(\u_core/u_control/_192_ ),
    .ZN(\u_core/u_control/_193_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_control/_441_  (.A1(\u_core/u_control/_188_ ),
    .A2(\u_core/u_control/_193_ ),
    .B(\u_core/net174 ),
    .ZN(\u_core/u_control/_194_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_control/_442_  (.A1(\u_core/u_control/_148_ ),
    .A2(\u_core/u_control/_180_ ),
    .B(\u_core/u_control/_187_ ),
    .C(\u_core/u_control/_194_ ),
    .ZN(\u_core/u_control/_195_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/_443_  (.A1(\u_core/u_control/_124_ ),
    .A2(\u_core/u_control/_195_ ),
    .Z(\u_core/jump ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_444_  (.A1(\u_core/u_control/_051_ ),
    .A2(\u_core/u_control/net175 ),
    .ZN(\u_core/u_control/_196_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_control/_445_  (.A1(\u_core/instr [4]),
    .A2(\u_core/net99 ),
    .A3(\u_core/u_control/_196_ ),
    .Z(\u_core/i_set ));
 gf180mcu_fd_sc_mcu9t5v0__and3_2 \u_core/u_control/_446_  (.A1(\u_core/u_control/_146_ ),
    .A2(\u_core/u_control/_147_ ),
    .A3(\u_core/u_control/_129_ ),
    .Z(\u_core/u_control/_197_ ));
 gf180mcu_fd_sc_mcu9t5v0__or3_1 \u_core/u_control/_447_  (.A1(\u_core/u_control/_159_ ),
    .A2(\u_core/u_control/_168_ ),
    .A3(\u_core/u_control/_179_ ),
    .Z(\u_core/u_control/_198_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai221_1 \u_core/u_control/_448_  (.A1(\u_core/u_control/_188_ ),
    .A2(\u_core/u_control/_193_ ),
    .B1(\u_core/u_control/_197_ ),
    .B2(\u_core/u_control/_198_ ),
    .C(\u_core/net174 ),
    .ZN(\u_core/u_control/_199_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_449_  (.A1(\u_core/u_control/net176 ),
    .A2(\u_core/u_control/_199_ ),
    .B(\u_core/net99 ),
    .ZN(\u_core/flow_hold ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_450_  (.I(\u_core/u_control/_028_ ),
    .ZN(\u_core/u_control/_200_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_451_  (.A1(\u_core/u_control/_049_ ),
    .A2(\u_core/execute ),
    .ZN(\u_core/u_control/_201_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_2 \u_core/u_control/_452_  (.A1(\u_core/u_control/_200_ ),
    .A2(\u_core/u_control/_201_ ),
    .ZN(\u_core/sp_up ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_453_  (.A1(\u_core/u_control/_087_ ),
    .A2(\u_core/u_control/_089_ ),
    .ZN(\u_core/u_control/_202_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_454_  (.A1(\u_core/u_control/_201_ ),
    .A2(\u_core/u_control/_202_ ),
    .ZN(\u_core/pull ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_455_  (.A1(trace_pc_7),
    .A2(\u_core/u_control/_032_ ),
    .ZN(\u_core/u_control/_203_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_456_  (.A1(\u_core/fetch_pc [7]),
    .A2(\u_core/u_control/net176 ),
    .ZN(\u_core/u_control/_204_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_457_  (.A1(\u_core/u_control/_203_ ),
    .A2(\u_core/u_control/_204_ ),
    .B(\u_core/u_control/_091_ ),
    .ZN(\u_core/push_data [7]));
 gf180mcu_fd_sc_mcu9t5v0__oai32_4 \u_core/u_control/_458_  (.A1(\u_core/u_control/_200_ ),
    .A2(\u_core/u_control/_122_ ),
    .A3(\u_core/u_control/_184_ ),
    .B1(\u_core/u_control/_202_ ),
    .B2(\u_core/u_control/net177 ),
    .ZN(\u_core/push ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_459_  (.I0(\u_core/z [8]),
    .I1(\u_core/u_control/relative [8]),
    .S(\u_core/u_control/_037_ ),
    .Z(\u_core/u_control/_205_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_460_  (.A1(\u_core/u_control/_049_ ),
    .A2(\u_core/u_control/_205_ ),
    .ZN(\u_core/u_control/_206_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_461_  (.A1(\u_core/u_control/pc8 ),
    .A2(\u_core/u_control/_051_ ),
    .ZN(\u_core/u_control/_207_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_462_  (.A1(\u_core/u_control/_032_ ),
    .A2(\u_core/u_control/_206_ ),
    .A3(\u_core/u_control/_207_ ),
    .ZN(\u_core/target [8]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_463_  (.I(\u_core/u_control/jumped ),
    .ZN(\u_core/u_control/_208_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_control/_464_  (.A1(\u_core/u_control/_194_ ),
    .A2(\u_core/u_control/_197_ ),
    .A3(\u_core/u_control/_198_ ),
    .B(\u_core/u_control/_208_ ),
    .ZN(\u_core/flow_done ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_465_  (.A1(irq[9]),
    .A2(\u_core/u_control/irq_before [9]),
    .ZN(\u_core/u_control/_209_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_466_  (.A1(irq[10]),
    .A2(\u_core/u_control/irq_before [10]),
    .A3(\u_core/u_control/_025_ ),
    .A4(\u_core/u_control/_209_ ),
    .ZN(\u_core/u_control/_210_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_467_  (.A1(\u_core/u_control/_031_ ),
    .A2(\u_core/u_control/_210_ ),
    .ZN(irq_ack_10));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_468_  (.A1(\u_core/instr [4]),
    .A2(\u_core/u_control/_156_ ),
    .ZN(\u_core/u_control/_211_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_469_  (.A1(\u_core/instr [7]),
    .A2(\u_core/u_control/_152_ ),
    .A3(\u_core/u_control/_044_ ),
    .A4(\u_core/u_control/_211_ ),
    .ZN(\u_core/u_control/_212_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_470_  (.A1(\u_core/u_control/net175 ),
    .A2(\u_core/u_control/_212_ ),
    .ZN(\u_core/wdr ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_471_  (.A1(\u_core/instr [7]),
    .A2(\u_core/u_control/_152_ ),
    .A3(\u_core/u_control/_044_ ),
    .A4(\u_core/u_control/_048_ ),
    .ZN(\u_core/u_control/_213_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_472_  (.A1(\u_core/instr [4]),
    .A2(\u_core/u_control/net175 ),
    .A3(\u_core/u_control/_213_ ),
    .ZN(\u_core/sleep ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_control/_473_  (.A1(rst_n),
    .A2(\u_core/u_control/_089_ ),
    .A3(\u_core/u_control/_196_ ),
    .ZN(\u_core/u_control/_214_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_474_  (.I0(\u_core/data [0]),
    .I1(\u_core/u_control/pc8 ),
    .S(\u_core/u_control/_214_ ),
    .Z(\u_core/u_control/_000_ ));
 gf180mcu_fd_sc_mcu9t5v0__buf_1 \u_core/u_control/_475_  (.I(rst_n),
    .Z(\u_core/u_control/_215_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_476_  (.A1(irq[1]),
    .A2(\u_core/u_control/_215_ ),
    .Z(\u_core/u_control/_001_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_477_  (.A1(irq[9]),
    .A2(\u_core/u_control/_215_ ),
    .Z(\u_core/u_control/_002_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_478_  (.A1(irq[8]),
    .A2(\u_core/u_control/_215_ ),
    .Z(\u_core/u_control/_003_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_479_  (.A1(irq[7]),
    .A2(\u_core/u_control/_215_ ),
    .Z(\u_core/u_control/_004_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_control/_480_  (.A1(\u_core/u_control/_116_ ),
    .A2(\u_core/u_control/_110_ ),
    .A3(\u_core/u_control/_113_ ),
    .A4(\u_core/u_control/_117_ ),
    .Z(\u_core/u_control/_216_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_481_  (.A1(\u_core/u_control/_108_ ),
    .A2(\u_core/u_control/_216_ ),
    .ZN(\u_core/u_control/_217_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_482_  (.A1(rst_n),
    .A2(\u_core/net180 ),
    .ZN(\u_core/u_control/_218_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_483_  (.I0(\u_core/u_control/_217_ ),
    .I1(\u_core/u_control/vector [0]),
    .S(\u_core/u_control/_218_ ),
    .Z(\u_core/u_control/_005_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_484_  (.A1(irq[6]),
    .A2(\u_core/u_control/_215_ ),
    .Z(\u_core/u_control/_006_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_485_  (.A1(irq[5]),
    .A2(\u_core/u_control/_215_ ),
    .Z(\u_core/u_control/_007_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_486_  (.A1(irq[4]),
    .A2(\u_core/u_control/_215_ ),
    .Z(\u_core/u_control/_008_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_487_  (.A1(irq[3]),
    .A2(\u_core/u_control/_215_ ),
    .Z(\u_core/u_control/_009_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_488_  (.A1(irq[2]),
    .A2(\u_core/u_control/_215_ ),
    .Z(\u_core/u_control/_010_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_489_  (.A1(\u_core/u_control/_018_ ),
    .A2(\u_core/u_control/_026_ ),
    .B(\u_core/u_control/_109_ ),
    .ZN(\u_core/u_control/_219_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_490_  (.I0(\u_core/u_control/_219_ ),
    .I1(\u_core/u_control/vector [3]),
    .S(\u_core/u_control/_218_ ),
    .Z(\u_core/u_control/_011_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_491_  (.A1(\u_core/u_control/_110_ ),
    .A2(\u_core/u_control/_112_ ),
    .A3(\u_core/u_control/_113_ ),
    .A4(\u_core/u_control/_114_ ),
    .ZN(\u_core/u_control/_220_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_492_  (.I0(\u_core/u_control/_220_ ),
    .I1(\u_core/u_control/vector [2]),
    .S(\u_core/u_control/_218_ ),
    .Z(\u_core/u_control/_012_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_493_  (.A1(irq[10]),
    .A2(rst_n),
    .Z(\u_core/u_control/_013_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/_494_  (.A1(\u_core/instr [8]),
    .A2(\u_core/instr [7]),
    .ZN(\u_core/u_control/_221_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_control/_495_  (.A1(\u_core/instr [6]),
    .A2(\u_core/instr [4]),
    .A3(\u_core/u_control/_189_ ),
    .A4(\u_core/u_control/_221_ ),
    .ZN(\u_core/u_control/_222_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_control/_496_  (.A1(\u_core/u_control/_036_ ),
    .A2(\u_core/u_control/net175 ),
    .A3(\u_core/u_control/_156_ ),
    .A4(\u_core/u_control/_222_ ),
    .ZN(\u_core/u_control/_223_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_control/_497_  (.A1(\u_core/u_control/one_more ),
    .A2(\u_core/u_control/net175 ),
    .B(\u_core/u_control/_223_ ),
    .C(\u_core/_000_ ),
    .ZN(\u_core/u_control/_224_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_control/_498_  (.A1(\u_core/u_control/_124_ ),
    .A2(\u_core/u_control/_195_ ),
    .B(\u_core/u_control/_196_ ),
    .C(\u_core/instr [4]),
    .ZN(\u_core/u_control/_225_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/_499_  (.I(rst_n),
    .ZN(\u_core/u_control/_226_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/_500_  (.A1(\u_core/u_control/_224_ ),
    .A2(\u_core/u_control/_225_ ),
    .B(\u_core/u_control/_226_ ),
    .ZN(\u_core/u_control/_014_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_control/_501_  (.A1(\u_core/u_control/_226_ ),
    .A2(\u_core/u_control/net176 ),
    .A3(\u_core/net99 ),
    .ZN(\u_core/u_control/_015_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_control/_502_  (.A1(\u_core/u_control/_110_ ),
    .A2(\u_core/u_control/_112_ ),
    .A3(\u_core/u_control/_117_ ),
    .A4(\u_core/u_control/_118_ ),
    .Z(\u_core/u_control/_227_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/_503_  (.A1(\u_core/u_control/_210_ ),
    .A2(\u_core/u_control/_227_ ),
    .ZN(\u_core/u_control/_228_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_control/_504_  (.I0(\u_core/u_control/_228_ ),
    .I1(\u_core/u_control/vector [1]),
    .S(\u_core/u_control/_218_ ),
    .Z(\u_core/u_control/_016_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/_505_  (.A1(\u_core/u_control/_215_ ),
    .A2(\u_core/u_control/_195_ ),
    .Z(\u_core/u_control/_017_ ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_506_  (.D(\u_core/u_control/_005_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/u_control/vector [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_507_  (.D(\u_core/u_control/_016_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/u_control/vector [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_508_  (.D(\u_core/u_control/_012_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/u_control/vector [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_509_  (.D(\u_core/u_control/_001_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_control/irq_before [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_510_  (.D(\u_core/u_control/_010_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/u_control/irq_before [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_511_  (.D(\u_core/u_control/_009_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_control/irq_before [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_512_  (.D(\u_core/u_control/_008_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_control/irq_before [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_513_  (.D(\u_core/u_control/_007_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_control/irq_before [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_514_  (.D(\u_core/u_control/_006_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_control/irq_before [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_515_  (.D(\u_core/u_control/_004_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/u_control/irq_before [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_516_  (.D(\u_core/u_control/_003_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_control/irq_before [8]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_517_  (.D(\u_core/u_control/_002_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/u_control/irq_before [9]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_518_  (.D(\u_core/u_control/_013_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/u_control/irq_before [10]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_519_  (.D(\u_core/u_control/_014_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_control/one_more ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_520_  (.D(\u_core/u_control/_015_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/u_control/entering ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_521_  (.D(\u_core/u_control/_011_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/u_control/vector [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_522_  (.D(\u_core/u_control/_017_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/u_control/jumped ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_control/_523_  (.D(\u_core/u_control/_000_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_control/pc8 ));
 gf180mcu_fd_sc_mcu9t5v0__tiel \u_core/u_control/_524_  (.ZN(\u_core/u_control/_229_ ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_control/place175  (.I(\u_core/u_control/_122_ ),
    .Z(\u_core/u_control/net175 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_control/place176  (.I(\u_core/u_control/net177 ),
    .Z(\u_core/u_control/net176 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_control/place177  (.I(\u_core/u_control/_056_ ),
    .Z(\u_core/u_control/net177 ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/u_target/_30_  (.A1(\u_core/fetch_pc [0]),
    .A2(\u_core/u_control/offset [0]),
    .Z(\u_core/u_control/u_target/_00_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/u_target/_31_  (.A1(\u_core/fetch_pc [0]),
    .A2(\u_core/u_control/offset [0]),
    .Z(\u_core/u_control/u_target/_01_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/u_target/_32_  (.A1(\u_core/u_control/_229_ ),
    .A2(\u_core/u_control/u_target/_00_ ),
    .B(\u_core/u_control/u_target/_01_ ),
    .ZN(\u_core/u_control/u_target/_02_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/u_target/_33_  (.I(\u_core/u_control/u_target/_02_ ),
    .ZN(\u_core/u_control/u_target/carries [1]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/u_target/_34_  (.A1(\u_core/fetch_pc [1]),
    .A2(\u_core/u_control/offset [1]),
    .Z(\u_core/u_control/u_target/_03_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/u_target/_35_  (.A1(\u_core/fetch_pc [1]),
    .A2(\u_core/u_control/offset [1]),
    .Z(\u_core/u_control/u_target/_04_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/u_target/_36_  (.A1(\u_core/u_control/u_target/carries [1]),
    .A2(\u_core/u_control/u_target/_03_ ),
    .B(\u_core/u_control/u_target/_04_ ),
    .ZN(\u_core/u_control/u_target/_05_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/u_target/_37_  (.I(\u_core/u_control/u_target/_05_ ),
    .ZN(\u_core/u_control/u_target/carries [2]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/u_target/_38_  (.A1(\u_core/fetch_pc [2]),
    .A2(\u_core/u_control/offset [2]),
    .Z(\u_core/u_control/u_target/_06_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/u_target/_39_  (.A1(\u_core/fetch_pc [2]),
    .A2(\u_core/u_control/offset [2]),
    .Z(\u_core/u_control/u_target/_07_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/u_target/_40_  (.A1(\u_core/u_control/u_target/carries [2]),
    .A2(\u_core/u_control/u_target/_06_ ),
    .B(\u_core/u_control/u_target/_07_ ),
    .ZN(\u_core/u_control/u_target/_08_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/u_target/_41_  (.I(\u_core/u_control/u_target/_08_ ),
    .ZN(\u_core/u_control/u_target/carries [3]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/u_target/_42_  (.A1(\u_core/fetch_pc [3]),
    .A2(\u_core/u_control/offset [3]),
    .Z(\u_core/u_control/u_target/_09_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/u_target/_43_  (.A1(\u_core/fetch_pc [3]),
    .A2(\u_core/u_control/offset [3]),
    .Z(\u_core/u_control/u_target/_10_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/u_target/_44_  (.A1(\u_core/u_control/u_target/carries [3]),
    .A2(\u_core/u_control/u_target/_09_ ),
    .B(\u_core/u_control/u_target/_10_ ),
    .ZN(\u_core/u_control/u_target/_11_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/u_target/_45_  (.I(\u_core/u_control/u_target/_11_ ),
    .ZN(\u_core/u_control/u_target/carries [4]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/u_target/_46_  (.A1(\u_core/fetch_pc [4]),
    .A2(\u_core/u_control/offset [4]),
    .Z(\u_core/u_control/u_target/_12_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_control/u_target/_47_  (.A1(\u_core/fetch_pc [4]),
    .A2(\u_core/u_control/offset [4]),
    .Z(\u_core/u_control/u_target/_13_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_control/u_target/_48_  (.A1(\u_core/u_control/u_target/carries [4]),
    .A2(\u_core/u_control/u_target/_12_ ),
    .B(\u_core/u_control/u_target/_13_ ),
    .ZN(\u_core/u_control/u_target/_14_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/u_target/_49_  (.I(\u_core/u_control/u_target/_14_ ),
    .ZN(\u_core/u_control/u_target/carries [5]));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_control/u_target/_50_  (.A1(\u_core/fetch_pc [5]),
    .A2(\u_core/u_control/offset [5]),
    .ZN(\u_core/u_control/u_target/_15_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/u_target/_51_  (.A1(\u_core/fetch_pc [5]),
    .A2(\u_core/u_control/offset [5]),
    .ZN(\u_core/u_control/u_target/_16_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_control/u_target/_52_  (.A1(\u_core/u_control/u_target/_14_ ),
    .A2(\u_core/u_control/u_target/_15_ ),
    .B(\u_core/u_control/u_target/_16_ ),
    .ZN(\u_core/u_control/u_target/carries [6]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/u_target/_53_  (.A1(\u_core/fetch_pc [6]),
    .A2(\u_core/u_control/offset [6]),
    .ZN(\u_core/u_control/u_target/_17_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/u_target/_54_  (.I(\u_core/u_control/u_target/_15_ ),
    .ZN(\u_core/u_control/u_target/_18_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_control/u_target/_55_  (.I(\u_core/u_control/u_target/_16_ ),
    .ZN(\u_core/u_control/u_target/_19_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_control/u_target/_56_  (.A1(\u_core/fetch_pc [6]),
    .A2(\u_core/u_control/offset [6]),
    .B1(\u_core/u_control/u_target/carries [5]),
    .B2(\u_core/u_control/u_target/_18_ ),
    .C(\u_core/u_control/u_target/_19_ ),
    .ZN(\u_core/u_control/u_target/_20_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/u_target/_57_  (.A1(\u_core/u_control/u_target/_17_ ),
    .A2(\u_core/u_control/u_target/_20_ ),
    .ZN(\u_core/u_control/u_target/carries [7]));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_control/u_target/_58_  (.A1(\u_core/fetch_pc [7]),
    .A2(\u_core/u_control/offset [7]),
    .A3(\u_core/u_control/u_target/carries [7]),
    .Z(\u_core/u_control/relative [7]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/u_target/_59_  (.A1(\u_core/fetch_pc [6]),
    .A2(\u_core/u_control/offset [6]),
    .ZN(\u_core/u_control/u_target/_21_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_control/u_target/_60_  (.A1(\u_core/fetch_pc [6]),
    .A2(\u_core/u_control/offset [6]),
    .Z(\u_core/u_control/u_target/_22_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/u_target/_61_  (.A1(\u_core/u_control/u_target/_21_ ),
    .A2(\u_core/u_control/u_target/_22_ ),
    .ZN(\u_core/u_control/u_target/_23_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_control/u_target/_62_  (.A1(\u_core/u_control/u_target/carries [6]),
    .A2(\u_core/u_control/u_target/_23_ ),
    .ZN(\u_core/u_control/relative [6]));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_control/u_target/_63_  (.A1(\u_core/u_control/u_target/_14_ ),
    .A2(\u_core/u_control/u_target/_18_ ),
    .ZN(\u_core/u_control/relative [5]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_control/u_target/_64_  (.A1(\u_core/fetch_pc [4]),
    .A2(\u_core/u_control/offset [4]),
    .A3(\u_core/u_control/u_target/_11_ ),
    .ZN(\u_core/u_control/relative [4]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_control/u_target/_65_  (.A1(\u_core/fetch_pc [3]),
    .A2(\u_core/u_control/offset [3]),
    .A3(\u_core/u_control/u_target/_08_ ),
    .ZN(\u_core/u_control/relative [3]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_control/u_target/_66_  (.A1(\u_core/fetch_pc [2]),
    .A2(\u_core/u_control/offset [2]),
    .A3(\u_core/u_control/u_target/_05_ ),
    .ZN(\u_core/u_control/relative [2]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_control/u_target/_67_  (.A1(\u_core/fetch_pc [1]),
    .A2(\u_core/u_control/offset [1]),
    .A3(\u_core/u_control/u_target/_02_ ),
    .ZN(\u_core/u_control/relative [1]));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_control/u_target/_68_  (.A1(\u_core/fetch_pc [0]),
    .A2(\u_core/u_control/offset [0]),
    .A3(\u_core/u_control/_229_ ),
    .Z(\u_core/u_control/relative [0]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/u_target/_69_  (.A1(\u_core/fetch_pc [7]),
    .A2(\u_core/u_control/offset [7]),
    .ZN(\u_core/u_control/u_target/_24_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_control/u_target/_70_  (.A1(\u_core/fetch_pc [8]),
    .A2(\u_core/u_control/offset [8]),
    .ZN(\u_core/u_control/u_target/_25_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_control/u_target/_71_  (.A1(\u_core/u_control/u_target/_14_ ),
    .A2(\u_core/u_control/u_target/_15_ ),
    .B(\u_core/u_control/u_target/_21_ ),
    .C(\u_core/u_control/u_target/_16_ ),
    .ZN(\u_core/u_control/u_target/_26_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_control/u_target/_72_  (.A1(\u_core/fetch_pc [7]),
    .A2(\u_core/u_control/offset [7]),
    .B1(\u_core/u_control/u_target/_22_ ),
    .B2(\u_core/u_control/u_target/_26_ ),
    .ZN(\u_core/u_control/u_target/_27_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/u_target/_73_  (.A1(\u_core/fetch_pc [8]),
    .A2(\u_core/u_control/offset [8]),
    .ZN(\u_core/u_control/u_target/_28_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_control/u_target/_74_  (.A1(\u_core/u_control/u_target/_24_ ),
    .A2(\u_core/u_control/u_target/_25_ ),
    .A3(\u_core/u_control/u_target/_27_ ),
    .B(\u_core/u_control/u_target/_28_ ),
    .ZN(\u_core/u_control/u_target/cout ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_control/u_target/_75_  (.A1(\u_core/fetch_pc [7]),
    .A2(\u_core/u_control/offset [7]),
    .ZN(\u_core/u_control/u_target/_29_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_control/u_target/_76_  (.A1(\u_core/u_control/u_target/_17_ ),
    .A2(\u_core/u_control/u_target/_20_ ),
    .A3(\u_core/u_control/u_target/_24_ ),
    .B(\u_core/u_control/u_target/_29_ ),
    .ZN(\u_core/u_control/u_target/carries [8]));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_control/u_target/_77_  (.A1(\u_core/fetch_pc [8]),
    .A2(\u_core/u_control/offset [8]),
    .A3(\u_core/u_control/u_target/carries [8]),
    .Z(\u_core/u_control/relative [8]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_315_  (.I(\u_core/push_data [0]),
    .ZN(\u_core/u_data/_038_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_2 \u_core/u_data/_316_  (.A1(\u_core/push ),
    .A2(\u_core/sp_up ),
    .Z(\u_core/u_data/_039_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_2 \u_core/u_data/_317_  (.A1(\u_core/pull ),
    .A2(\u_core/u_data/_039_ ),
    .Z(\u_core/u_data/_040_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_320_  (.I(\u_core/instr [8]),
    .ZN(\u_core/u_data/_043_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_321_  (.I(\u_core/instr [15]),
    .ZN(\u_core/u_data/_044_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_322_  (.A1(\u_core/instr [10]),
    .A2(\u_core/instr [13]),
    .Z(\u_core/u_data/_045_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_323_  (.A1(\u_core/instr [11]),
    .A2(\u_core/instr [12]),
    .ZN(\u_core/u_data/_046_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_324_  (.A1(\u_core/u_data/_044_ ),
    .A2(\u_core/instr [14]),
    .A3(\u_core/u_data/_045_ ),
    .A4(\u_core/u_data/_046_ ),
    .ZN(\u_core/u_data/_047_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_325_  (.A1(\u_core/u_data/_043_ ),
    .A2(\u_core/u_data/net179 ),
    .ZN(\u_core/u_data/_048_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_326_  (.I(\u_core/u_data/_048_ ),
    .ZN(\u_core/u_data/_049_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_327_  (.A1(\u_core/instr [9]),
    .A2(\u_core/u_data/_049_ ),
    .B(\u_core/u_data/net171 ),
    .ZN(\u_core/u_data/_050_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_328_  (.A1(\u_core/rd [0]),
    .A2(\u_core/u_data/_048_ ),
    .ZN(\u_core/u_data/_051_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_329_  (.A1(\u_core/u_data/_038_ ),
    .A2(\u_core/u_data/net172 ),
    .B1(\u_core/u_data/_050_ ),
    .B2(\u_core/u_data/_051_ ),
    .ZN(io_wdata_0));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/_330_  (.A1(\u_core/net187 ),
    .A2(\u_core/instr [2]),
    .Z(\u_core/u_data/_052_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_331_  (.A1(\u_core/u_data/_044_ ),
    .A2(\u_core/instr [14]),
    .A3(\u_core/instr [11]),
    .A4(\u_core/u_data/_045_ ),
    .ZN(\u_core/u_data/_053_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_332_  (.A1(\u_core/net185 ),
    .A2(\u_core/net184 ),
    .ZN(\u_core/u_data/_054_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_333_  (.I(\u_core/u_data/_054_ ),
    .ZN(\u_core/u_data/_055_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_data/_334_  (.A1(\u_core/instr [12]),
    .A2(\u_core/u_data/_052_ ),
    .A3(\u_core/u_data/_053_ ),
    .A4(\u_core/u_data/_055_ ),
    .Z(\u_core/u_data/_056_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_2 \u_core/u_data/_336_  (.A1(\u_core/u_data/net173 ),
    .A2(\u_core/u_data/_056_ ),
    .ZN(\u_core/u_data/_058_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_338_  (.I0(\u_core/u_data/sp [8]),
    .I1(\u_core/pointer [8]),
    .S(\u_core/u_data/net167 ),
    .Z(\u_core/u_data/_000_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_339_  (.A1(\u_core/pull ),
    .A2(\u_core/u_data/net192 ),
    .ZN(\u_core/u_data/_060_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_341_  (.I(\u_core/instr [13]),
    .ZN(\u_core/u_data/_062_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_data/_342_  (.A1(\u_core/u_data/_044_ ),
    .A2(\u_core/instr [14]),
    .A3(\u_core/u_data/_062_ ),
    .ZN(\u_core/u_data/_063_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_344_  (.A1(\u_core/u_data/net179 ),
    .A2(\u_core/u_data/net178 ),
    .Z(\u_core/u_data/_065_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_345_  (.A1(\u_core/u_data/net170 ),
    .A2(\u_core/u_data/_065_ ),
    .ZN(\u_core/u_data/_066_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/_346_  (.A1(\u_core/u_data/net154 ),
    .A2(\u_core/u_data/_066_ ),
    .Z(\u_core/byte_addr [8]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_347_  (.I0(\u_core/u_data/sp [7]),
    .I1(\u_core/pointer [7]),
    .S(\u_core/u_data/net167 ),
    .Z(\u_core/u_data/_010_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_348_  (.I(\u_core/u_data/sp [7]),
    .ZN(\u_core/u_data/_067_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_349_  (.I(\u_core/instr [12]),
    .ZN(\u_core/u_data/_068_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_350_  (.A1(\u_core/u_data/_068_ ),
    .A2(\u_core/u_data/net170 ),
    .A3(\u_core/u_data/net178 ),
    .ZN(\u_core/u_data/_069_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_351_  (.A1(\u_core/u_data/net179 ),
    .A2(\u_core/u_data/net178 ),
    .ZN(\u_core/u_data/_070_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_352_  (.A1(\u_core/pointer [7]),
    .A2(\u_core/u_data/net167 ),
    .A3(\u_core/u_data/_070_ ),
    .ZN(\u_core/u_data/_071_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai221_1 \u_core/u_data/_353_  (.A1(\u_core/u_data/_067_ ),
    .A2(\u_core/u_data/net167 ),
    .B1(\u_core/u_data/_069_ ),
    .B2(\u_core/instr [8]),
    .C(\u_core/u_data/_071_ ),
    .ZN(\u_core/byte_addr [7]));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_354_  (.A1(\u_core/instr [12]),
    .A2(\u_core/u_data/_052_ ),
    .A3(\u_core/u_data/_053_ ),
    .A4(\u_core/u_data/_055_ ),
    .ZN(\u_core/u_data/_072_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_356_  (.A1(\u_core/pointer [6]),
    .A2(\u_core/u_data/net170 ),
    .A3(\u_core/u_data/_072_ ),
    .ZN(\u_core/u_data/_074_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_357_  (.A1(\u_core/u_data/net171 ),
    .A2(\u_core/u_data/_056_ ),
    .B(\u_core/u_data/sp [6]),
    .ZN(\u_core/u_data/_075_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/_358_  (.A1(\u_core/u_data/_074_ ),
    .A2(\u_core/u_data/_075_ ),
    .Z(\u_core/u_data/_076_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_359_  (.I(\u_core/u_data/_076_ ),
    .ZN(\u_core/u_data/_009_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_360_  (.A1(\u_core/u_data/_043_ ),
    .A2(\u_core/u_data/_069_ ),
    .Z(\u_core/u_data/_077_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_361_  (.A1(\u_core/u_data/_065_ ),
    .A2(\u_core/u_data/_074_ ),
    .B(\u_core/u_data/_075_ ),
    .C(\u_core/u_data/_077_ ),
    .ZN(\u_core/byte_addr [6]));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_362_  (.A1(\u_core/pointer [5]),
    .A2(\u_core/u_data/net170 ),
    .A3(\u_core/u_data/_072_ ),
    .ZN(\u_core/u_data/_078_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_364_  (.A1(\u_core/instr [10]),
    .A2(\u_core/u_data/net170 ),
    .A3(\u_core/u_data/net178 ),
    .ZN(\u_core/u_data/_080_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_365_  (.A1(\u_core/u_data/net171 ),
    .A2(\u_core/u_data/_056_ ),
    .B(\u_core/u_data/sp [5]),
    .ZN(\u_core/u_data/_081_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_366_  (.A1(\u_core/u_data/_065_ ),
    .A2(\u_core/u_data/net166 ),
    .B(\u_core/u_data/_080_ ),
    .C(\u_core/u_data/_081_ ),
    .ZN(io_addr_5));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_367_  (.A1(\u_core/u_data/_056_ ),
    .A2(\u_core/u_data/_065_ ),
    .ZN(\u_core/u_data/_082_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/_368_  (.A1(\u_core/instr [9]),
    .A2(\u_core/u_data/net178 ),
    .B1(\u_core/u_data/_082_ ),
    .B2(\u_core/pointer [4]),
    .C1(\u_core/instr [7]),
    .C2(\u_core/u_data/net179 ),
    .ZN(\u_core/u_data/_083_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_369_  (.A1(\u_core/u_data/net191 ),
    .A2(\u_core/u_data/_056_ ),
    .B(\u_core/u_data/sp [4]),
    .ZN(\u_core/u_data/_084_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_2 \u_core/u_data/_370_  (.A1(\u_core/u_data/net172 ),
    .A2(\u_core/u_data/_083_ ),
    .B(\u_core/u_data/_084_ ),
    .ZN(net61));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/_371_  (.A1(\u_core/net187 ),
    .A2(\u_core/u_data/net178 ),
    .B1(\u_core/u_data/_082_ ),
    .B2(\u_core/pointer [3]),
    .C1(\u_core/instr [6]),
    .C2(\u_core/u_data/net179 ),
    .ZN(\u_core/u_data/_085_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_372_  (.A1(\u_core/u_data/net191 ),
    .A2(\u_core/u_data/_056_ ),
    .B(\u_core/u_data/sp [3]),
    .ZN(\u_core/u_data/_086_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_2 \u_core/u_data/_373_  (.A1(\u_core/u_data/net172 ),
    .A2(\u_core/u_data/_085_ ),
    .B(\u_core/u_data/_086_ ),
    .ZN(io_addr_3));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/_374_  (.A1(\u_core/instr [2]),
    .A2(\u_core/u_data/net178 ),
    .B1(\u_core/u_data/_082_ ),
    .B2(\u_core/pointer [2]),
    .C1(\u_core/instr [5]),
    .C2(\u_core/u_data/net179 ),
    .ZN(\u_core/u_data/_087_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_375_  (.A1(\u_core/u_data/net191 ),
    .A2(\u_core/u_data/_056_ ),
    .B(\u_core/u_data/sp [2]),
    .ZN(\u_core/u_data/_088_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_2 \u_core/u_data/_376_  (.A1(\u_core/u_data/net172 ),
    .A2(\u_core/u_data/_087_ ),
    .B(\u_core/u_data/_088_ ),
    .ZN(net59));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/_377_  (.A1(\u_core/net185 ),
    .A2(\u_core/u_data/net178 ),
    .B1(\u_core/u_data/_082_ ),
    .B2(\u_core/pointer [1]),
    .C1(\u_core/instr [4]),
    .C2(\u_core/u_data/net179 ),
    .ZN(\u_core/u_data/_089_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_378_  (.A1(\u_core/u_data/_040_ ),
    .A2(\u_core/u_data/_056_ ),
    .B(\u_core/u_data/sp [1]),
    .ZN(\u_core/u_data/_090_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_4 \u_core/u_data/_379_  (.A1(\u_core/u_data/_089_ ),
    .A2(\u_core/u_data/net172 ),
    .B(\u_core/u_data/_090_ ),
    .ZN(net58));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_380_  (.I(\u_core/u_data/sp [0]),
    .ZN(\u_core/u_data/_091_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/_381_  (.A1(\u_core/net187 ),
    .A2(\u_core/u_data/net179 ),
    .B1(\u_core/u_data/net178 ),
    .B2(\u_core/net184 ),
    .C1(\u_core/u_data/_082_ ),
    .C2(\u_core/pointer [0]),
    .ZN(\u_core/u_data/_092_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai22_4 \u_core/u_data/_382_  (.A1(\u_core/u_data/_091_ ),
    .A2(\u_core/u_data/_058_ ),
    .B1(\u_core/u_data/_092_ ),
    .B2(\u_core/u_data/net172 ),
    .ZN(net45));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_383_  (.A1(\u_core/rd [6]),
    .A2(\u_core/u_data/_048_ ),
    .ZN(\u_core/u_data/_093_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_384_  (.A1(\u_core/u_data/_050_ ),
    .A2(\u_core/u_data/_093_ ),
    .ZN(\u_core/u_data/_094_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_385_  (.A1(\u_core/push_data [6]),
    .A2(\u_core/u_data/net168 ),
    .B(\u_core/u_data/_094_ ),
    .ZN(\u_core/u_data/_095_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_386_  (.I(\u_core/u_data/_095_ ),
    .ZN(io_wdata_6));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_387_  (.I(\u_core/push_data [5]),
    .ZN(\u_core/u_data/_096_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_388_  (.A1(\u_core/rd [5]),
    .A2(\u_core/u_data/_048_ ),
    .ZN(\u_core/u_data/_097_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_389_  (.A1(\u_core/u_data/_096_ ),
    .A2(\u_core/u_data/net172 ),
    .B1(\u_core/u_data/_050_ ),
    .B2(\u_core/u_data/_097_ ),
    .ZN(io_wdata_5));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_390_  (.A1(\u_core/rd [4]),
    .A2(\u_core/u_data/_048_ ),
    .ZN(\u_core/u_data/_098_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_391_  (.A1(\u_core/u_data/_050_ ),
    .A2(\u_core/u_data/_098_ ),
    .ZN(\u_core/u_data/_099_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_392_  (.A1(\u_core/push_data [4]),
    .A2(\u_core/u_data/net168 ),
    .B(\u_core/u_data/_099_ ),
    .ZN(\u_core/u_data/_100_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_393_  (.I(\u_core/u_data/_100_ ),
    .ZN(io_wdata_4));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_394_  (.A1(\u_core/rd [3]),
    .A2(\u_core/u_data/_048_ ),
    .ZN(\u_core/u_data/_101_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_395_  (.A1(\u_core/u_data/_050_ ),
    .A2(\u_core/u_data/_101_ ),
    .ZN(\u_core/u_data/_102_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_396_  (.A1(\u_core/push_data [3]),
    .A2(\u_core/u_data/net168 ),
    .B(\u_core/u_data/_102_ ),
    .ZN(\u_core/u_data/_103_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_397_  (.I(\u_core/u_data/_103_ ),
    .ZN(io_wdata_3));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_398_  (.A1(\u_core/rd [2]),
    .A2(\u_core/u_data/_048_ ),
    .ZN(\u_core/u_data/_104_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_399_  (.A1(\u_core/u_data/_050_ ),
    .A2(\u_core/u_data/_104_ ),
    .ZN(\u_core/u_data/_105_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_400_  (.A1(\u_core/push_data [2]),
    .A2(\u_core/u_data/net168 ),
    .B(\u_core/u_data/_105_ ),
    .ZN(\u_core/u_data/_106_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_401_  (.I(\u_core/u_data/_106_ ),
    .ZN(io_wdata_2));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_402_  (.I(\u_core/push_data [1]),
    .ZN(\u_core/u_data/_107_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_403_  (.A1(\u_core/rd [1]),
    .A2(\u_core/u_data/_048_ ),
    .ZN(\u_core/u_data/_108_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_404_  (.A1(\u_core/u_data/_107_ ),
    .A2(\u_core/u_data/net172 ),
    .B1(\u_core/u_data/_050_ ),
    .B2(\u_core/u_data/_108_ ),
    .ZN(io_wdata_1));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_405_  (.I0(\u_core/u_data/sp [14]),
    .I1(\u_core/pointer [14]),
    .S(\u_core/u_data/net167 ),
    .Z(\u_core/u_data/_006_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_406_  (.I0(\u_core/u_data/sp [13]),
    .I1(\u_core/pointer [13]),
    .S(\u_core/u_data/net167 ),
    .Z(\u_core/u_data/_005_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_407_  (.I0(\u_core/u_data/sp [12]),
    .I1(\u_core/pointer [12]),
    .S(\u_core/u_data/net167 ),
    .Z(\u_core/u_data/_004_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_408_  (.I0(\u_core/u_data/sp [11]),
    .I1(\u_core/pointer [11]),
    .S(\u_core/u_data/net167 ),
    .Z(\u_core/u_data/_003_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_409_  (.I0(\u_core/u_data/sp [10]),
    .I1(\u_core/pointer [10]),
    .S(\u_core/u_data/net167 ),
    .Z(\u_core/u_data/_002_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_410_  (.I0(\u_core/u_data/sp [9]),
    .I1(\u_core/pointer [9]),
    .S(\u_core/u_data/net167 ),
    .Z(\u_core/u_data/_001_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/_411_  (.A1(\u_core/u_data/_078_ ),
    .A2(\u_core/u_data/_081_ ),
    .Z(\u_core/u_data/_109_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_412_  (.I(\u_core/u_data/_109_ ),
    .ZN(\u_core/u_data/_008_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_413_  (.A1(\u_core/pointer [4]),
    .A2(\u_core/u_data/net169 ),
    .A3(\u_core/u_data/_072_ ),
    .ZN(\u_core/u_data/_110_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_414_  (.A1(\u_core/u_data/net164 ),
    .A2(\u_core/u_data/_110_ ),
    .ZN(\u_core/u_data/_016_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_415_  (.A1(\u_core/pointer [3]),
    .A2(\u_core/u_data/net169 ),
    .A3(\u_core/u_data/_072_ ),
    .ZN(\u_core/u_data/_111_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_416_  (.A1(\u_core/u_data/net163 ),
    .A2(\u_core/u_data/_111_ ),
    .ZN(\u_core/u_data/_015_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_417_  (.A1(\u_core/pointer [2]),
    .A2(\u_core/u_data/net169 ),
    .A3(\u_core/u_data/_072_ ),
    .ZN(\u_core/u_data/_112_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_418_  (.A1(\u_core/u_data/net162 ),
    .A2(\u_core/u_data/_112_ ),
    .ZN(\u_core/u_data/_014_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_419_  (.A1(\u_core/pointer [1]),
    .A2(\u_core/u_data/net170 ),
    .A3(\u_core/u_data/_072_ ),
    .ZN(\u_core/u_data/_113_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_420_  (.A1(\u_core/u_data/net161 ),
    .A2(\u_core/u_data/_113_ ),
    .ZN(\u_core/u_data/_013_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_421_  (.A1(\u_core/u_data/net170 ),
    .A2(\u_core/u_data/_072_ ),
    .B(\u_core/u_data/_091_ ),
    .ZN(\u_core/u_data/_114_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_data/_422_  (.A1(\u_core/pointer [0]),
    .A2(\u_core/u_data/net170 ),
    .A3(\u_core/u_data/_072_ ),
    .Z(\u_core/u_data/_115_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_423_  (.A1(\u_core/u_data/_114_ ),
    .A2(\u_core/u_data/_115_ ),
    .Z(\u_core/u_data/_012_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_424_  (.I(\u_core/net185 ),
    .ZN(\u_core/u_data/_116_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_425_  (.A1(\u_core/u_data/_116_ ),
    .A2(\u_core/net184 ),
    .ZN(\u_core/u_data/_117_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_426_  (.A1(\u_core/instr [2]),
    .A2(\u_core/u_data/_117_ ),
    .ZN(\u_core/u_data/_118_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_427_  (.A1(\u_core/u_data/_048_ ),
    .A2(\u_core/u_data/net173 ),
    .ZN(\u_core/u_data/_119_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_428_  (.I(\u_core/instr [2]),
    .ZN(\u_core/u_data/_120_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_429_  (.A1(\u_core/net187 ),
    .A2(\u_core/u_data/_120_ ),
    .Z(\u_core/u_data/_121_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/_430_  (.A1(\u_core/u_data/_116_ ),
    .A2(\u_core/net184 ),
    .Z(\u_core/u_data/_122_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_data/_431_  (.A1(\u_core/instr [12]),
    .A2(\u_core/u_data/_053_ ),
    .A3(\u_core/u_data/_121_ ),
    .A4(\u_core/u_data/_122_ ),
    .Z(\u_core/u_data/_123_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_433_  (.A1(\u_core/instr [12]),
    .A2(\u_core/u_data/_053_ ),
    .A3(\u_core/u_data/_121_ ),
    .A4(\u_core/u_data/_117_ ),
    .ZN(\u_core/u_data/_125_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_434_  (.A1(\u_core/net185 ),
    .A2(\u_core/net184 ),
    .ZN(\u_core/u_data/_126_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_435_  (.A1(\u_core/instr [12]),
    .A2(\u_core/u_data/_052_ ),
    .A3(\u_core/u_data/_053_ ),
    .A4(\u_core/u_data/_126_ ),
    .ZN(\u_core/u_data/_127_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_436_  (.A1(\u_core/u_data/_068_ ),
    .A2(\u_core/u_data/_120_ ),
    .A3(\u_core/u_data/_053_ ),
    .A4(\u_core/u_data/_126_ ),
    .ZN(\u_core/u_data/_128_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_437_  (.A1(\u_core/u_data/_072_ ),
    .A2(\u_core/u_data/_125_ ),
    .A3(\u_core/u_data/_127_ ),
    .A4(\u_core/u_data/_128_ ),
    .ZN(\u_core/u_data/_129_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/_438_  (.A1(\u_core/u_data/_065_ ),
    .A2(\u_core/u_data/_123_ ),
    .A3(\u_core/u_data/_129_ ),
    .B(\u_core/net174 ),
    .ZN(\u_core/u_data/_130_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_439_  (.A1(\u_core/waited [2]),
    .A2(\u_core/waited [1]),
    .Z(\u_core/u_data/_131_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_440_  (.A1(\u_core/instr [12]),
    .A2(\u_core/u_data/_053_ ),
    .A3(\u_core/u_data/_121_ ),
    .A4(\u_core/u_data/_122_ ),
    .ZN(\u_core/u_data/_132_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_441_  (.A1(\u_core/instr [9]),
    .A2(\u_core/u_data/_132_ ),
    .B(\u_core/u_data/_125_ ),
    .C(\u_core/u_data/_072_ ),
    .ZN(\u_core/u_data/_133_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_data/_442_  (.A1(\u_core/waited [0]),
    .A2(\u_core/u_data/_133_ ),
    .Z(\u_core/u_data/_134_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_data/_443_  (.A1(\u_core/instr [11]),
    .A2(\u_core/u_data/net178 ),
    .B1(\u_core/u_data/_070_ ),
    .B2(\u_core/instr [9]),
    .C(\u_core/u_data/_049_ ),
    .ZN(\u_core/u_data/_135_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_444_  (.A1(\u_core/u_data/_130_ ),
    .A2(\u_core/u_data/_131_ ),
    .A3(\u_core/u_data/_134_ ),
    .A4(\u_core/u_data/_135_ ),
    .ZN(\u_core/u_data/_136_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_445_  (.A1(\u_core/push ),
    .A2(\u_core/u_data/_136_ ),
    .Z(\u_core/u_data/_137_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_2 \u_core/u_data/_446_  (.A1(\u_core/u_data/_068_ ),
    .A2(\u_core/u_data/net171 ),
    .A3(\u_core/u_data/_070_ ),
    .ZN(\u_core/u_data/_138_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_447_  (.A1(\u_core/u_data/net166 ),
    .A2(\u_core/u_data/_081_ ),
    .B(\u_core/u_data/_138_ ),
    .ZN(\u_core/u_data/_139_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/_448_  (.A1(\u_core/u_data/net164 ),
    .A2(\u_core/u_data/_110_ ),
    .B1(\u_core/u_data/_111_ ),
    .B2(\u_core/u_data/net163 ),
    .C1(\u_core/u_data/_112_ ),
    .C2(\u_core/u_data/net162 ),
    .ZN(\u_core/u_data/_140_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_data/_449_  (.A1(\u_core/instr [10]),
    .A2(\u_core/instr [9]),
    .A3(\u_core/u_data/_052_ ),
    .A4(\u_core/u_data/_138_ ),
    .Z(\u_core/u_data/_141_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_450_  (.A1(\u_core/u_data/_139_ ),
    .A2(\u_core/u_data/_140_ ),
    .B(\u_core/u_data/_141_ ),
    .ZN(\u_core/u_data/_142_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_451_  (.A1(\u_core/u_data/net179 ),
    .A2(\u_core/u_data/net178 ),
    .B(\u_core/u_data/net170 ),
    .C(\u_core/instr [12]),
    .ZN(\u_core/u_data/_143_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_452_  (.A1(\u_core/u_data/_116_ ),
    .A2(\u_core/u_data/net165 ),
    .ZN(\u_core/u_data/_144_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_453_  (.A1(\u_core/u_data/net161 ),
    .A2(\u_core/u_data/_113_ ),
    .B(\u_core/u_data/_138_ ),
    .ZN(\u_core/u_data/_145_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_454_  (.A1(\u_core/net184 ),
    .A2(\u_core/u_data/_143_ ),
    .Z(\u_core/u_data/_146_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/_455_  (.A1(\u_core/u_data/_114_ ),
    .A2(\u_core/u_data/_115_ ),
    .A3(\u_core/u_data/_138_ ),
    .B(\u_core/u_data/_146_ ),
    .ZN(\u_core/u_data/_147_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_456_  (.I(\u_core/u_data/sp [9]),
    .ZN(\u_core/u_data/_148_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_457_  (.I(\u_core/u_data/sp [15]),
    .ZN(\u_core/u_data/_149_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_458_  (.I(\u_core/u_data/sp [13]),
    .ZN(\u_core/u_data/_150_ ));
 gf180mcu_fd_sc_mcu9t5v0__or3_1 \u_core/u_data/_459_  (.A1(\u_core/u_data/sp [7]),
    .A2(\u_core/u_data/sp [8]),
    .A3(\u_core/u_data/sp [10]),
    .Z(\u_core/u_data/_151_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_460_  (.A1(\u_core/u_data/sp [6]),
    .A2(\u_core/u_data/sp [11]),
    .A3(\u_core/u_data/sp [12]),
    .A4(\u_core/u_data/_151_ ),
    .ZN(\u_core/u_data/_152_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_461_  (.A1(\u_core/u_data/_148_ ),
    .A2(\u_core/u_data/_149_ ),
    .A3(\u_core/u_data/_150_ ),
    .A4(\u_core/u_data/_152_ ),
    .ZN(\u_core/u_data/_153_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_data/_462_  (.A1(\u_core/u_data/net170 ),
    .A2(\u_core/u_data/_072_ ),
    .B(\u_core/u_data/_153_ ),
    .C(\u_core/u_data/sp [14]),
    .ZN(\u_core/u_data/_154_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_data/_463_  (.A1(\u_core/pointer [11]),
    .A2(\u_core/pointer [9]),
    .A3(\u_core/pointer [15]),
    .ZN(\u_core/u_data/_155_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_464_  (.A1(\u_core/pointer [8]),
    .A2(\u_core/pointer [7]),
    .ZN(\u_core/u_data/_156_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_465_  (.A1(\u_core/pointer [6]),
    .A2(\u_core/pointer [14]),
    .A3(\u_core/pointer [13]),
    .A4(\u_core/pointer [12]),
    .ZN(\u_core/u_data/_157_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_466_  (.A1(\u_core/u_data/_155_ ),
    .A2(\u_core/u_data/_156_ ),
    .A3(\u_core/u_data/_157_ ),
    .ZN(\u_core/u_data/_158_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_467_  (.A1(\u_core/pointer [10]),
    .A2(\u_core/u_data/net171 ),
    .A3(\u_core/u_data/_056_ ),
    .A4(\u_core/u_data/_158_ ),
    .ZN(\u_core/u_data/_159_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/_468_  (.A1(\u_core/u_data/_138_ ),
    .A2(\u_core/u_data/_154_ ),
    .A3(\u_core/u_data/_159_ ),
    .B(\u_core/u_data/_069_ ),
    .ZN(\u_core/u_data/_160_ ));
 gf180mcu_fd_sc_mcu9t5v0__or4_1 \u_core/u_data/_469_  (.A1(\u_core/u_data/_144_ ),
    .A2(\u_core/u_data/_145_ ),
    .A3(\u_core/u_data/_147_ ),
    .A4(\u_core/u_data/_160_ ),
    .Z(\u_core/u_data/_161_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_470_  (.A1(\u_core/u_data/net127 ),
    .A2(\u_core/u_data/_161_ ),
    .Z(\u_core/u_data/_162_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_471_  (.A1(\u_core/u_data/_144_ ),
    .A2(\u_core/u_data/_145_ ),
    .Z(\u_core/u_data/_163_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_472_  (.I(\u_core/u_data/sp [4]),
    .ZN(\u_core/u_data/_164_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_473_  (.A1(\u_core/u_data/net169 ),
    .A2(\u_core/u_data/_072_ ),
    .B(\u_core/u_data/_164_ ),
    .ZN(\u_core/u_data/_165_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_data/_474_  (.A1(\u_core/pointer [4]),
    .A2(\u_core/u_data/net169 ),
    .A3(\u_core/u_data/_072_ ),
    .Z(\u_core/u_data/_166_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_data/_475_  (.A1(\u_core/pointer [3]),
    .A2(\u_core/u_data/net169 ),
    .A3(\u_core/u_data/_072_ ),
    .Z(\u_core/u_data/_167_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_476_  (.I(\u_core/u_data/sp [3]),
    .ZN(\u_core/u_data/_168_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_477_  (.A1(\u_core/u_data/net169 ),
    .A2(\u_core/u_data/_072_ ),
    .B(\u_core/u_data/_168_ ),
    .ZN(\u_core/u_data/_169_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_data/_478_  (.A1(\u_core/pointer [2]),
    .A2(\u_core/u_data/net169 ),
    .A3(\u_core/u_data/_072_ ),
    .Z(\u_core/u_data/_170_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_479_  (.I(\u_core/u_data/sp [2]),
    .ZN(\u_core/u_data/_171_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_480_  (.A1(\u_core/u_data/net169 ),
    .A2(\u_core/u_data/_072_ ),
    .B(\u_core/u_data/_171_ ),
    .ZN(\u_core/u_data/_172_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai222_1 \u_core/u_data/_481_  (.A1(\u_core/u_data/_165_ ),
    .A2(\u_core/u_data/_166_ ),
    .B1(\u_core/u_data/_167_ ),
    .B2(\u_core/u_data/_169_ ),
    .C1(\u_core/u_data/_170_ ),
    .C2(\u_core/u_data/_172_ ),
    .ZN(\u_core/u_data/_173_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_482_  (.A1(\u_core/instr [10]),
    .A2(\u_core/instr [9]),
    .A3(\u_core/u_data/_052_ ),
    .A4(\u_core/u_data/_138_ ),
    .ZN(\u_core/u_data/_174_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/_483_  (.A1(\u_core/u_data/_109_ ),
    .A2(\u_core/u_data/_138_ ),
    .A3(\u_core/u_data/_173_ ),
    .B(\u_core/u_data/_174_ ),
    .ZN(\u_core/u_data/_175_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_484_  (.A1(\u_core/u_data/_163_ ),
    .A2(\u_core/u_data/_175_ ),
    .B(\u_core/u_data/net130 ),
    .ZN(\u_core/u_data/_176_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_485_  (.A1(\u_core/u_data/_137_ ),
    .A2(\u_core/u_data/_162_ ),
    .A3(\u_core/u_data/net104 ),
    .ZN(\u_core/u_data/_177_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_486_  (.A1(\u_core/u_data/_118_ ),
    .A2(\u_core/u_data/_119_ ),
    .B(\u_core/u_data/_177_ ),
    .ZN(io_wmask_6));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_487_  (.A1(\u_core/instr [2]),
    .A2(\u_core/u_data/_122_ ),
    .ZN(\u_core/u_data/_178_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_488_  (.A1(\u_core/u_data/_119_ ),
    .A2(\u_core/u_data/_178_ ),
    .B(\u_core/u_data/_177_ ),
    .ZN(io_wmask_5));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_489_  (.A1(\u_core/instr [2]),
    .A2(\u_core/u_data/_126_ ),
    .ZN(\u_core/u_data/_179_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_490_  (.A1(\u_core/u_data/_119_ ),
    .A2(\u_core/u_data/_179_ ),
    .B(\u_core/u_data/_177_ ),
    .ZN(io_wmask_4));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_491_  (.A1(\u_core/u_data/_120_ ),
    .A2(\u_core/u_data/_055_ ),
    .ZN(\u_core/u_data/_180_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_492_  (.A1(\u_core/u_data/_119_ ),
    .A2(\u_core/u_data/_180_ ),
    .B(\u_core/u_data/_177_ ),
    .ZN(io_wmask_3));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_493_  (.A1(\u_core/u_data/_120_ ),
    .A2(\u_core/u_data/_117_ ),
    .ZN(\u_core/u_data/_181_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_494_  (.A1(\u_core/u_data/_119_ ),
    .A2(\u_core/u_data/_181_ ),
    .B(\u_core/u_data/_177_ ),
    .ZN(io_wmask_2));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_495_  (.A1(\u_core/u_data/_120_ ),
    .A2(\u_core/u_data/_122_ ),
    .ZN(\u_core/u_data/_182_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_496_  (.A1(\u_core/u_data/_119_ ),
    .A2(\u_core/u_data/_182_ ),
    .B(\u_core/u_data/_177_ ),
    .ZN(io_wmask_1));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_497_  (.A1(\u_core/u_data/_120_ ),
    .A2(\u_core/u_data/_126_ ),
    .ZN(\u_core/u_data/_183_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_498_  (.A1(\u_core/u_data/_183_ ),
    .A2(\u_core/u_data/_119_ ),
    .B(\u_core/u_data/_177_ ),
    .ZN(io_wmask_0));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_499_  (.I0(\u_core/u_data/sp [15]),
    .I1(\u_core/pointer [15]),
    .S(\u_core/u_data/net167 ),
    .Z(\u_core/u_data/_007_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_500_  (.A1(io_rdata[6]),
    .A2(\u_core/u_data/_162_ ),
    .A3(\u_core/u_data/net104 ),
    .ZN(\u_core/u_data/_184_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_501_  (.A1(\u_core/u_data/net127 ),
    .A2(\u_core/u_data/_161_ ),
    .ZN(\u_core/u_data/_185_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_502_  (.I(\u_core/u_data/_066_ ),
    .ZN(\u_core/u_data/_186_ ));
 gf180mcu_fd_sc_mcu9t5v0__or4_1 \u_core/u_data/_503_  (.A1(\u_core/u_data/_186_ ),
    .A2(\u_core/u_data/_005_ ),
    .A3(\u_core/u_data/_003_ ),
    .A4(\u_core/u_data/_002_ ),
    .Z(\u_core/u_data/_187_ ));
 gf180mcu_fd_sc_mcu9t5v0__or4_1 \u_core/u_data/_504_  (.A1(\u_core/u_data/_076_ ),
    .A2(\u_core/u_data/_008_ ),
    .A3(\u_core/u_data/_004_ ),
    .A4(\u_core/u_data/_001_ ),
    .Z(\u_core/u_data/_188_ ));
 gf180mcu_fd_sc_mcu9t5v0__or4_1 \u_core/u_data/_505_  (.A1(\u_core/u_data/_000_ ),
    .A2(\u_core/u_data/_010_ ),
    .A3(\u_core/u_data/_006_ ),
    .A4(\u_core/u_data/_007_ ),
    .Z(\u_core/u_data/_189_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_506_  (.A1(\u_core/instr [10]),
    .A2(\u_core/u_data/_077_ ),
    .Z(\u_core/u_data/_190_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_2 \u_core/u_data/_507_  (.A1(\u_core/u_data/_187_ ),
    .A2(\u_core/u_data/_188_ ),
    .A3(\u_core/u_data/_189_ ),
    .B(\u_core/u_data/_190_ ),
    .ZN(\u_core/u_data/_191_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_508_  (.A1(\u_core/u_data/sp [6]),
    .A2(\u_core/u_data/net118 ),
    .B1(\u_core/u_data/net103 ),
    .B2(\u_core/u_data/ram_rdata [6]),
    .ZN(\u_core/u_data/_192_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_509_  (.A1(\u_core/u_data/_144_ ),
    .A2(\u_core/u_data/_145_ ),
    .ZN(\u_core/u_data/_193_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_510_  (.I0(\u_core/net184 ),
    .I1(\u_core/u_data/_012_ ),
    .S(\u_core/u_data/net165 ),
    .Z(\u_core/u_data/_194_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_511_  (.A1(\u_core/u_data/_193_ ),
    .A2(\u_core/u_data/_194_ ),
    .A3(\u_core/u_data/_142_ ),
    .A4(\u_core/u_data/net130 ),
    .ZN(\u_core/u_data/_195_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_512_  (.A1(\u_core/u_data/_193_ ),
    .A2(\u_core/u_data/_147_ ),
    .A3(\u_core/u_data/_142_ ),
    .A4(\u_core/u_data/net130 ),
    .ZN(\u_core/u_data/_196_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_513_  (.A1(\u_core/u_data/sp [14]),
    .A2(\u_core/u_data/net116 ),
    .B1(\u_core/u_data/net115 ),
    .B2(\u_core/sreg [6]),
    .ZN(\u_core/u_data/_197_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_514_  (.A1(\u_core/u_data/_184_ ),
    .A2(\u_core/u_data/_192_ ),
    .A3(\u_core/u_data/_197_ ),
    .ZN(\u_core/data [6]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_515_  (.I(\u_core/byte_valid ),
    .ZN(\u_core/u_data/_198_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_516_  (.I0(\u_core/byte_data [6]),
    .I1(\u_core/data [6]),
    .S(\u_core/u_data/_198_ ),
    .Z(\u_core/load_data [6]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_517_  (.I(io_rdata[5]),
    .ZN(\u_core/u_data/_199_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_518_  (.A1(\u_core/u_data/_162_ ),
    .A2(\u_core/u_data/net104 ),
    .ZN(\u_core/u_data/_200_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/_519_  (.A1(\u_core/u_data/sp [5]),
    .A2(\u_core/u_data/net118 ),
    .B1(\u_core/u_data/net116 ),
    .B2(\u_core/u_data/sp [13]),
    .C1(\u_core/u_data/net103 ),
    .C2(\u_core/u_data/ram_rdata [5]),
    .ZN(\u_core/u_data/_201_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_520_  (.A1(\u_core/sreg [5]),
    .A2(\u_core/u_data/net115 ),
    .ZN(\u_core/u_data/_202_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_521_  (.A1(\u_core/u_data/_199_ ),
    .A2(\u_core/u_data/_200_ ),
    .B(\u_core/u_data/_202_ ),
    .C(\u_core/u_data/_201_ ),
    .ZN(\u_core/data [5]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_522_  (.I0(\u_core/byte_data [5]),
    .I1(\u_core/data [5]),
    .S(\u_core/u_data/_198_ ),
    .Z(\u_core/load_data [5]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_523_  (.A1(\u_core/u_data/sp [4]),
    .A2(\u_core/u_data/net118 ),
    .B1(\u_core/u_data/ram_rdata [4]),
    .B2(\u_core/u_data/net103 ),
    .ZN(\u_core/u_data/_203_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_524_  (.A1(io_rdata[4]),
    .A2(\u_core/u_data/_162_ ),
    .A3(\u_core/u_data/net104 ),
    .ZN(\u_core/u_data/_204_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_525_  (.A1(\u_core/u_data/sp [12]),
    .A2(\u_core/u_data/net116 ),
    .B1(\u_core/u_data/net115 ),
    .B2(\u_core/sreg [4]),
    .ZN(\u_core/u_data/_205_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_526_  (.A1(\u_core/u_data/_204_ ),
    .A2(\u_core/u_data/_203_ ),
    .A3(\u_core/u_data/_205_ ),
    .ZN(\u_core/data [4]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_527_  (.I0(\u_core/byte_data [4]),
    .I1(\u_core/data [4]),
    .S(\u_core/u_data/_198_ ),
    .Z(\u_core/load_data [4]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_528_  (.A1(\u_core/u_data/sp [3]),
    .A2(\u_core/u_data/net117 ),
    .B1(\u_core/u_data/ram_rdata [3]),
    .B2(\u_core/u_data/net102 ),
    .ZN(\u_core/u_data/_206_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_529_  (.A1(io_rdata[3]),
    .A2(\u_core/u_data/_162_ ),
    .A3(\u_core/u_data/net104 ),
    .ZN(\u_core/u_data/_207_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_530_  (.A1(\u_core/u_data/sp [11]),
    .A2(\u_core/u_data/net116 ),
    .B1(\u_core/u_data/net115 ),
    .B2(\u_core/sreg [3]),
    .ZN(\u_core/u_data/_208_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_531_  (.A1(\u_core/u_data/_207_ ),
    .A2(\u_core/u_data/_206_ ),
    .A3(\u_core/u_data/_208_ ),
    .ZN(\u_core/data [3]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_532_  (.I0(\u_core/byte_data [3]),
    .I1(\u_core/data [3]),
    .S(\u_core/u_data/_198_ ),
    .Z(\u_core/load_data [3]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_533_  (.A1(\u_core/u_data/sp [2]),
    .A2(\u_core/u_data/net117 ),
    .B1(\u_core/u_data/net102 ),
    .B2(\u_core/u_data/ram_rdata [2]),
    .ZN(\u_core/u_data/_209_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_534_  (.A1(io_rdata[2]),
    .A2(\u_core/u_data/_162_ ),
    .A3(\u_core/u_data/net104 ),
    .ZN(\u_core/u_data/_210_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_535_  (.A1(\u_core/u_data/sp [10]),
    .A2(\u_core/u_data/net116 ),
    .B1(\u_core/u_data/net115 ),
    .B2(\u_core/sreg [2]),
    .ZN(\u_core/u_data/_211_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_536_  (.A1(\u_core/u_data/_209_ ),
    .A2(\u_core/u_data/_210_ ),
    .A3(\u_core/u_data/_211_ ),
    .ZN(\u_core/data [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_537_  (.I0(\u_core/byte_data [2]),
    .I1(\u_core/data [2]),
    .S(\u_core/u_data/_198_ ),
    .Z(\u_core/load_data [2]));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_538_  (.A1(io_rdata[1]),
    .A2(\u_core/u_data/_162_ ),
    .A3(\u_core/u_data/net104 ),
    .ZN(\u_core/u_data/_212_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_539_  (.A1(\u_core/u_data/sp [1]),
    .A2(\u_core/u_data/net117 ),
    .B1(\u_core/u_data/net102 ),
    .B2(\u_core/u_data/ram_rdata [1]),
    .ZN(\u_core/u_data/_213_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_540_  (.A1(\u_core/u_data/sp [9]),
    .A2(\u_core/u_data/net116 ),
    .B1(\u_core/u_data/net115 ),
    .B2(\u_core/sreg [1]),
    .ZN(\u_core/u_data/_214_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_541_  (.A1(\u_core/u_data/_212_ ),
    .A2(\u_core/u_data/_213_ ),
    .A3(\u_core/u_data/_214_ ),
    .ZN(\u_core/data [1]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_542_  (.I0(\u_core/byte_data [1]),
    .I1(\u_core/data [1]),
    .S(\u_core/u_data/_198_ ),
    .Z(\u_core/load_data [1]));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_543_  (.A1(\u_core/u_data/sp [0]),
    .A2(\u_core/u_data/net118 ),
    .B1(\u_core/u_data/ram_rdata [0]),
    .B2(\u_core/u_data/net103 ),
    .ZN(\u_core/u_data/_215_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_544_  (.A1(io_rdata[0]),
    .A2(\u_core/u_data/_162_ ),
    .A3(\u_core/u_data/net104 ),
    .ZN(\u_core/u_data/_216_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_545_  (.A1(\u_core/u_data/sp [8]),
    .A2(\u_core/u_data/net116 ),
    .B1(\u_core/u_data/net115 ),
    .B2(\u_core/sreg [0]),
    .ZN(\u_core/u_data/_217_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_546_  (.A1(\u_core/u_data/_216_ ),
    .A2(\u_core/u_data/_215_ ),
    .A3(\u_core/u_data/_217_ ),
    .ZN(\u_core/data [0]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_547_  (.I0(\u_core/byte_data [0]),
    .I1(\u_core/data [0]),
    .S(\u_core/u_data/_198_ ),
    .Z(\u_core/load_data [0]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_548_  (.I0(\u_core/instr [6]),
    .I1(\u_core/u_data/byte_num [2]),
    .S(\u_core/byte_valid ),
    .Z(\u_core/load_num [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_549_  (.I0(\u_core/instr [5]),
    .I1(\u_core/u_data/byte_num [1]),
    .S(\u_core/byte_valid ),
    .Z(\u_core/load_num [1]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_550_  (.I0(\u_core/instr [4]),
    .I1(\u_core/u_data/byte_num [0]),
    .S(\u_core/byte_valid ),
    .Z(\u_core/load_num [0]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_551_  (.I(\u_core/push_data [7]),
    .ZN(\u_core/u_data/_218_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_552_  (.A1(\u_core/rd [7]),
    .A2(\u_core/u_data/_048_ ),
    .ZN(\u_core/u_data/_219_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_553_  (.A1(\u_core/u_data/_218_ ),
    .A2(\u_core/u_data/net172 ),
    .B1(\u_core/u_data/_050_ ),
    .B2(\u_core/u_data/_219_ ),
    .ZN(io_wdata_7));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_554_  (.A1(\u_core/pointer [9]),
    .A2(\u_core/u_data/net167 ),
    .ZN(\u_core/u_data/_220_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai22_1 \u_core/u_data/_555_  (.A1(\u_core/u_data/_148_ ),
    .A2(\u_core/u_data/net167 ),
    .B1(\u_core/u_data/_065_ ),
    .B2(\u_core/u_data/_220_ ),
    .ZN(\u_core/byte_addr [9]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_556_  (.A1(\u_core/u_data/net168 ),
    .A2(\u_core/u_data/_072_ ),
    .ZN(\u_core/u_data/_221_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_557_  (.I(\u_core/u_data/net193 ),
    .ZN(\u_core/u_data/_222_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_558_  (.A1(\u_core/instr [9]),
    .A2(\u_core/u_data/_125_ ),
    .ZN(\u_core/u_data/_223_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_559_  (.A1(\u_core/u_data/_072_ ),
    .A2(\u_core/u_data/_125_ ),
    .B(\u_core/u_data/net171 ),
    .ZN(\u_core/u_data/_224_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_560_  (.A1(\u_core/u_data/_223_ ),
    .A2(\u_core/u_data/_224_ ),
    .ZN(\u_core/u_data/_225_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_561_  (.A1(\u_core/u_data/_222_ ),
    .A2(\u_core/u_data/_225_ ),
    .ZN(\u_core/u_data/_226_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_data/_562_  (.A1(\u_core/u_data/_072_ ),
    .A2(\u_core/u_data/_125_ ),
    .A3(\u_core/u_data/_127_ ),
    .A4(\u_core/u_data/_128_ ),
    .Z(\u_core/u_data/_227_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_563_  (.A1(\u_core/u_data/_065_ ),
    .A2(\u_core/u_data/_123_ ),
    .ZN(\u_core/u_data/_228_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_564_  (.I(\u_core/net174 ),
    .ZN(\u_core/u_data/_229_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_565_  (.A1(\u_core/u_data/_227_ ),
    .A2(\u_core/u_data/_228_ ),
    .B(\u_core/u_data/_229_ ),
    .ZN(\u_core/u_data/_230_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_566_  (.A1(\u_core/waited [2]),
    .A2(\u_core/waited [1]),
    .ZN(\u_core/u_data/_231_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_data/_567_  (.A1(\u_core/waited [0]),
    .A2(\u_core/u_data/_133_ ),
    .ZN(\u_core/u_data/_232_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_568_  (.A1(\u_core/instr [9]),
    .A2(\u_core/u_data/_056_ ),
    .ZN(\u_core/u_data/_233_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_569_  (.A1(\u_core/u_data/_132_ ),
    .A2(\u_core/u_data/_233_ ),
    .ZN(\u_core/u_data/_234_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_data/_570_  (.A1(\u_core/u_data/_230_ ),
    .A2(\u_core/u_data/_231_ ),
    .A3(\u_core/u_data/_232_ ),
    .A4(\u_core/u_data/_234_ ),
    .Z(\u_core/u_data/_235_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_571_  (.A1(\u_core/u_data/_223_ ),
    .A2(\u_core/u_data/_224_ ),
    .B(\u_core/u_data/net193 ),
    .ZN(\u_core/u_data/_236_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_572_  (.A1(\u_core/waited [0]),
    .A2(\u_core/u_data/_131_ ),
    .ZN(\u_core/u_data/_237_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/_573_  (.A1(\u_core/u_data/_236_ ),
    .A2(\u_core/u_data/_237_ ),
    .Z(\u_core/u_data/_238_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_574_  (.A1(\u_core/u_data/_226_ ),
    .A2(\u_core/u_data/_235_ ),
    .B(\u_core/u_data/_238_ ),
    .C(\u_core/u_data/_230_ ),
    .ZN(\u_core/u_data/_239_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_575_  (.A1(\u_core/u_data/_221_ ),
    .A2(\u_core/u_data/_239_ ),
    .ZN(\u_core/pointer_write ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_2 \u_core/u_data/_576_  (.A1(\u_core/u_data/_221_ ),
    .A2(\u_core/u_data/_236_ ),
    .ZN(\u_core/u_data/_017_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_577_  (.I(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/up ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_578_  (.A1(\u_core/instr [2]),
    .A2(\u_core/u_data/_055_ ),
    .ZN(\u_core/u_data/_240_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_579_  (.A1(\u_core/u_data/_119_ ),
    .A2(\u_core/u_data/_240_ ),
    .B(\u_core/u_data/_177_ ),
    .ZN(io_wmask_7));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_data/_580_  (.A1(\u_core/u_data/_130_ ),
    .A2(\u_core/u_data/_131_ ),
    .A3(\u_core/u_data/_134_ ),
    .ZN(\u_core/u_data/_241_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_581_  (.A1(\u_core/u_data/_241_ ),
    .A2(\u_core/u_data/_135_ ),
    .B(\u_core/pull ),
    .ZN(\u_core/u_data/_242_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_582_  (.A1(\u_core/u_data/_200_ ),
    .A2(\u_core/u_data/_242_ ),
    .ZN(io_read));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_583_  (.A1(\u_core/u_data/net127 ),
    .A2(\u_core/u_data/net130 ),
    .ZN(\u_core/u_data/_243_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_data/_584_  (.A1(\u_core/u_data/_137_ ),
    .A2(\u_core/u_data/_163_ ),
    .A3(\u_core/u_data/_194_ ),
    .A4(\u_core/u_data/_243_ ),
    .Z(\u_core/sreg_write ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/_585_  (.A1(\u_core/u_data/_137_ ),
    .A2(\u_core/u_data/net102 ),
    .Z(\u_core/u_data/_011_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_586_  (.A1(io_rdata[7]),
    .A2(\u_core/u_data/_162_ ),
    .A3(\u_core/u_data/net104 ),
    .ZN(\u_core/u_data/_244_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_587_  (.A1(\u_core/u_data/sp [7]),
    .A2(\u_core/u_data/net118 ),
    .B1(\u_core/u_data/net103 ),
    .B2(\u_core/u_data/ram_rdata [7]),
    .ZN(\u_core/u_data/_245_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_588_  (.A1(\u_core/u_data/sp [15]),
    .A2(\u_core/u_data/net116 ),
    .B1(\u_core/u_data/net115 ),
    .B2(\u_core/sreg [7]),
    .ZN(\u_core/u_data/_246_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_589_  (.A1(\u_core/u_data/_244_ ),
    .A2(\u_core/u_data/_245_ ),
    .A3(\u_core/u_data/_246_ ),
    .ZN(\u_core/data [7]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_590_  (.I0(\u_core/byte_data [7]),
    .I1(\u_core/data [7]),
    .S(\u_core/u_data/_198_ ),
    .Z(\u_core/load_data [7]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_591_  (.I0(\u_core/instr [7]),
    .I1(\u_core/u_data/byte_num [3]),
    .S(\u_core/byte_valid ),
    .Z(\u_core/load_num [3]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_592_  (.I(\u_core/u_data/net160 ),
    .ZN(\u_core/u_data/_247_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_593_  (.A1(\u_core/u_data/_247_ ),
    .A2(\u_core/u_data/net159 ),
    .A3(\u_core/u_data/net156 ),
    .A4(\u_core/u_data/_187_ ),
    .ZN(\u_core/u_data/_248_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_594_  (.A1(\u_core/u_data/net132 ),
    .A2(\u_core/u_data/net158 ),
    .A3(\u_core/u_data/net157 ),
    .ZN(\u_core/u_data/_249_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_595_  (.A1(\u_core/u_data/net154 ),
    .A2(\u_core/u_data/_066_ ),
    .A3(\u_core/u_data/net133 ),
    .A4(\u_core/u_data/net159 ),
    .ZN(\u_core/u_data/_250_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor4_1 \u_core/u_data/_596_  (.A1(\u_core/u_data/net160 ),
    .A2(\u_core/u_data/net156 ),
    .A3(\u_core/u_data/_249_ ),
    .A4(\u_core/u_data/_250_ ),
    .ZN(\u_core/u_data/_251_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_597_  (.A1(\u_core/instr [8]),
    .A2(\u_core/u_data/net179 ),
    .ZN(\u_core/u_data/_252_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/_598_  (.A1(\u_core/u_data/_241_ ),
    .A2(\u_core/u_data/_135_ ),
    .A3(\u_core/u_data/_252_ ),
    .ZN(\u_core/u_data/_253_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/_599_  (.A1(\u_core/u_data/_248_ ),
    .A2(\u_core/u_data/_251_ ),
    .A3(\u_core/u_data/_253_ ),
    .B(\u_core/u_data/_198_ ),
    .ZN(\u_core/load ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_600_  (.A1(\u_core/u_data/_248_ ),
    .A2(\u_core/u_data/_251_ ),
    .ZN(\u_core/u_data/_254_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_601_  (.A1(\u_core/u_data/_254_ ),
    .A2(\u_core/u_data/_253_ ),
    .ZN(\u_core/byte_req ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_602_  (.A1(\u_core/u_data/_241_ ),
    .A2(\u_core/u_data/_252_ ),
    .ZN(\u_core/u_data/_255_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_603_  (.A1(\u_core/u_data/_255_ ),
    .A2(\u_core/byte_req ),
    .B(\u_core/u_data/_198_ ),
    .ZN(\u_core/data_done ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_604_  (.I(\u_core/u_data/_251_ ),
    .ZN(\u_core/u_data/_256_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_605_  (.A1(\u_core/u_data/_256_ ),
    .A2(\u_core/u_data/_253_ ),
    .ZN(\u_core/byte_nvm ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_606_  (.A1(\u_core/u_data/_231_ ),
    .A2(\u_core/u_data/_232_ ),
    .B(\u_core/u_data/_130_ ),
    .ZN(\u_core/data_hold ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/_607_  (.A1(\u_core/u_data/_230_ ),
    .A2(\u_core/u_data/_231_ ),
    .A3(\u_core/u_data/_232_ ),
    .A4(\u_core/u_data/_234_ ),
    .ZN(\u_core/u_data/_257_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_608_  (.A1(\u_core/u_data/_236_ ),
    .A2(\u_core/u_data/_237_ ),
    .ZN(\u_core/u_data/_258_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_data/_609_  (.A1(\u_core/u_data/_236_ ),
    .A2(\u_core/u_data/_257_ ),
    .B(\u_core/u_data/_258_ ),
    .C(\u_core/u_data/_130_ ),
    .ZN(\u_core/u_data/_259_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_data/_610_  (.A1(\u_core/u_data/_137_ ),
    .A2(\u_core/u_data/net118 ),
    .B1(\u_core/u_data/_259_ ),
    .B2(\u_core/u_data/_221_ ),
    .C(\u_core/u_data/net192 ),
    .ZN(\u_core/u_data/_260_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_612_  (.A1(\u_core/u_data/_221_ ),
    .A2(\u_core/u_data/_259_ ),
    .B(\u_core/u_data/net192 ),
    .ZN(\u_core/u_data/_262_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_614_  (.A1(\u_core/net134 ),
    .A2(\u_core/u_data/_262_ ),
    .ZN(\u_core/u_data/_264_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_615_  (.A1(\u_core/u_data/net193 ),
    .A2(\u_core/push ),
    .ZN(\u_core/u_data/_265_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_616_  (.A1(\u_core/u_data/_265_ ),
    .A2(\u_core/u_data/_239_ ),
    .B(\u_core/u_data/net167 ),
    .ZN(\u_core/u_data/_266_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_618_  (.A1(\u_core/pointer_next [1]),
    .A2(\u_core/u_data/_266_ ),
    .B1(\u_core/u_data/net101 ),
    .B2(\u_core/u_data/sp [1]),
    .ZN(\u_core/u_data/_268_ ));
 gf180mcu_fd_sc_mcu9t5v0__buf_1 \u_core/u_data/_619_  (.I(rst_n),
    .Z(\u_core/u_data/_269_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_620_  (.A1(\u_core/u_data/net101 ),
    .A2(\u_core/u_data/_264_ ),
    .B(\u_core/u_data/_268_ ),
    .C(\u_core/u_data/_269_ ),
    .ZN(\u_core/u_data/_018_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_621_  (.A1(\u_core/net155 ),
    .A2(\u_core/u_data/_262_ ),
    .ZN(\u_core/u_data/_270_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/_622_  (.A1(\u_core/pointer_next [0]),
    .A2(\u_core/u_data/_266_ ),
    .B1(\u_core/u_data/net101 ),
    .B2(\u_core/u_data/sp [0]),
    .ZN(\u_core/u_data/_271_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_623_  (.A1(\u_core/u_data/net101 ),
    .A2(\u_core/u_data/_270_ ),
    .B(\u_core/u_data/_271_ ),
    .C(\u_core/u_data/_269_ ),
    .ZN(\u_core/u_data/_019_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_624_  (.A1(\u_core/u_data/_137_ ),
    .A2(\u_core/u_data/net116 ),
    .ZN(\u_core/u_data/_272_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_625_  (.A1(\u_core/u_data/_262_ ),
    .A2(\u_core/u_data/_272_ ),
    .ZN(\u_core/u_data/_273_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_626_  (.I(\u_core/pointer_next [14]),
    .ZN(\u_core/u_data/_274_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_627_  (.I0(\u_core/u_data/_274_ ),
    .I1(\u_core/u_data/_095_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_275_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/_628_  (.A1(\u_core/u_data/_137_ ),
    .A2(\u_core/u_data/net116 ),
    .Z(\u_core/u_data/_276_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/_629_  (.A1(\u_core/u_data/sp [14]),
    .A2(\u_core/u_data/_266_ ),
    .A3(\u_core/u_data/_276_ ),
    .B(rst_n),
    .ZN(\u_core/u_data/_277_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_630_  (.A1(\u_core/u_data/_273_ ),
    .A2(\u_core/u_data/_275_ ),
    .B(\u_core/u_data/_277_ ),
    .ZN(\u_core/u_data/_020_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/_631_  (.A1(\u_core/u_data/_266_ ),
    .A2(\u_core/u_data/_276_ ),
    .ZN(\u_core/u_data/_278_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_632_  (.A1(\u_core/net135 ),
    .A2(\u_core/u_data/_262_ ),
    .ZN(\u_core/u_data/_279_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_633_  (.I(\u_core/pointer_next [13]),
    .ZN(\u_core/u_data/_280_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_634_  (.I0(\u_core/u_data/_280_ ),
    .I1(\u_core/u_data/_276_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_281_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_635_  (.I(rst_n),
    .ZN(\u_core/u_data/_282_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_data/_636_  (.A1(\u_core/u_data/_150_ ),
    .A2(\u_core/u_data/_278_ ),
    .B1(\u_core/u_data/_279_ ),
    .B2(\u_core/u_data/_281_ ),
    .C(\u_core/u_data/_282_ ),
    .ZN(\u_core/u_data/_021_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_637_  (.A1(\u_core/net129 ),
    .A2(\u_core/u_data/_262_ ),
    .ZN(\u_core/u_data/_283_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_638_  (.I(\u_core/pointer_next [15]),
    .ZN(\u_core/u_data/_284_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_639_  (.I0(\u_core/u_data/_284_ ),
    .I1(\u_core/u_data/_276_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_285_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_data/_640_  (.A1(\u_core/u_data/_149_ ),
    .A2(\u_core/u_data/_278_ ),
    .B1(\u_core/u_data/_283_ ),
    .B2(\u_core/u_data/_285_ ),
    .C(\u_core/u_data/_282_ ),
    .ZN(\u_core/u_data/_022_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_641_  (.I(\u_core/pointer_next [12]),
    .ZN(\u_core/u_data/_286_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_642_  (.I0(\u_core/u_data/_286_ ),
    .I1(\u_core/u_data/_100_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_287_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/_643_  (.A1(\u_core/u_data/sp [12]),
    .A2(\u_core/u_data/_266_ ),
    .A3(\u_core/u_data/_276_ ),
    .B(rst_n),
    .ZN(\u_core/u_data/_288_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_644_  (.A1(\u_core/u_data/_273_ ),
    .A2(\u_core/u_data/_287_ ),
    .B(\u_core/u_data/_288_ ),
    .ZN(\u_core/u_data/_023_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_645_  (.I(\u_core/pointer_next [11]),
    .ZN(\u_core/u_data/_289_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_646_  (.I0(\u_core/u_data/_289_ ),
    .I1(\u_core/u_data/_103_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_290_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/_647_  (.A1(\u_core/u_data/sp [11]),
    .A2(\u_core/u_data/_266_ ),
    .A3(\u_core/u_data/_276_ ),
    .B(rst_n),
    .ZN(\u_core/u_data/_291_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_648_  (.A1(\u_core/u_data/_273_ ),
    .A2(\u_core/u_data/_290_ ),
    .B(\u_core/u_data/_291_ ),
    .ZN(\u_core/u_data/_024_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_649_  (.I(\u_core/pointer_next [10]),
    .ZN(\u_core/u_data/_292_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_650_  (.I0(\u_core/u_data/_292_ ),
    .I1(\u_core/u_data/_106_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_293_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/_651_  (.A1(\u_core/u_data/sp [10]),
    .A2(\u_core/u_data/_266_ ),
    .A3(\u_core/u_data/_276_ ),
    .B(rst_n),
    .ZN(\u_core/u_data/_294_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_652_  (.A1(\u_core/u_data/_273_ ),
    .A2(\u_core/u_data/_293_ ),
    .B(\u_core/u_data/_294_ ),
    .ZN(\u_core/u_data/_025_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_653_  (.A1(\u_core/pointer_next [9]),
    .A2(\u_core/u_data/_266_ ),
    .ZN(\u_core/u_data/_295_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_654_  (.A1(\u_core/net134 ),
    .A2(\u_core/u_data/_272_ ),
    .B(\u_core/u_data/_262_ ),
    .ZN(\u_core/u_data/_296_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_data/_655_  (.A1(\u_core/u_data/_148_ ),
    .A2(\u_core/u_data/_278_ ),
    .B1(\u_core/u_data/_295_ ),
    .B2(\u_core/u_data/_296_ ),
    .C(\u_core/u_data/_282_ ),
    .ZN(\u_core/u_data/_026_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_656_  (.I(\u_core/u_data/sp [8]),
    .ZN(\u_core/u_data/_297_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_657_  (.A1(\u_core/pointer_next [8]),
    .A2(\u_core/u_data/_266_ ),
    .ZN(\u_core/u_data/_298_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/_658_  (.A1(\u_core/net155 ),
    .A2(\u_core/u_data/_272_ ),
    .B(\u_core/u_data/_262_ ),
    .ZN(\u_core/u_data/_299_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_data/_659_  (.A1(\u_core/u_data/_297_ ),
    .A2(\u_core/u_data/_278_ ),
    .B1(\u_core/u_data/_298_ ),
    .B2(\u_core/u_data/_299_ ),
    .C(\u_core/u_data/_282_ ),
    .ZN(\u_core/u_data/_027_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_660_  (.I0(\u_core/u_data/byte_num [2]),
    .I1(\u_core/instr [6]),
    .S(\u_core/u_data/_269_ ),
    .Z(\u_core/u_data/_028_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_661_  (.I0(\u_core/u_data/byte_num [1]),
    .I1(\u_core/instr [5]),
    .S(\u_core/u_data/_269_ ),
    .Z(\u_core/u_data/_029_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_662_  (.I0(\u_core/u_data/byte_num [0]),
    .I1(\u_core/instr [4]),
    .S(\u_core/u_data/_269_ ),
    .Z(\u_core/u_data/_030_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_663_  (.I(\u_core/pointer_next [6]),
    .ZN(\u_core/u_data/_300_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_664_  (.I0(\u_core/u_data/_300_ ),
    .I1(\u_core/u_data/_095_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_301_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_665_  (.A1(\u_core/u_data/sp [6]),
    .A2(\u_core/u_data/net101 ),
    .ZN(\u_core/u_data/_302_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_666_  (.A1(\u_core/u_data/net101 ),
    .A2(\u_core/u_data/_301_ ),
    .B(\u_core/u_data/_302_ ),
    .C(\u_core/u_data/_269_ ),
    .ZN(\u_core/u_data/_031_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_667_  (.I(\u_core/u_data/sp [5]),
    .ZN(\u_core/u_data/_303_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_668_  (.A1(\u_core/pointer_next [5]),
    .A2(\u_core/u_data/_266_ ),
    .B(\u_core/u_data/net101 ),
    .ZN(\u_core/u_data/_304_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_data/_669_  (.A1(\u_core/u_data/_303_ ),
    .A2(\u_core/u_data/net101 ),
    .B1(\u_core/u_data/_279_ ),
    .B2(\u_core/u_data/_304_ ),
    .C(\u_core/u_data/_282_ ),
    .ZN(\u_core/u_data/_032_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/_670_  (.A1(\u_core/pointer_next [7]),
    .A2(\u_core/u_data/_266_ ),
    .B(\u_core/u_data/net101 ),
    .ZN(\u_core/u_data/_305_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_data/_671_  (.A1(\u_core/u_data/_067_ ),
    .A2(\u_core/u_data/net101 ),
    .B1(\u_core/u_data/_283_ ),
    .B2(\u_core/u_data/_305_ ),
    .C(\u_core/u_data/_282_ ),
    .ZN(\u_core/u_data/_033_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_672_  (.I(\u_core/pointer_next [4]),
    .ZN(\u_core/u_data/_306_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_673_  (.I0(\u_core/u_data/_306_ ),
    .I1(\u_core/u_data/_100_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_307_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_674_  (.A1(\u_core/u_data/sp [4]),
    .A2(\u_core/u_data/net101 ),
    .ZN(\u_core/u_data/_308_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_675_  (.A1(\u_core/u_data/net101 ),
    .A2(\u_core/u_data/_307_ ),
    .B(\u_core/u_data/_308_ ),
    .C(\u_core/u_data/_269_ ),
    .ZN(\u_core/u_data/_034_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_676_  (.I0(\u_core/u_data/byte_num [3]),
    .I1(\u_core/instr [7]),
    .S(\u_core/u_data/_269_ ),
    .Z(\u_core/u_data/_035_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_677_  (.I(\u_core/pointer_next [3]),
    .ZN(\u_core/u_data/_309_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_678_  (.I0(\u_core/u_data/_309_ ),
    .I1(\u_core/u_data/_103_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_310_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_679_  (.A1(\u_core/u_data/sp [3]),
    .A2(\u_core/u_data/net101 ),
    .ZN(\u_core/u_data/_311_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_680_  (.A1(\u_core/u_data/net101 ),
    .A2(\u_core/u_data/_310_ ),
    .B(\u_core/u_data/_311_ ),
    .C(\u_core/u_data/_269_ ),
    .ZN(\u_core/u_data/_036_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/_681_  (.I(\u_core/pointer_next [2]),
    .ZN(\u_core/u_data/_312_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/_682_  (.I0(\u_core/u_data/_312_ ),
    .I1(\u_core/u_data/_106_ ),
    .S(\u_core/u_data/_262_ ),
    .Z(\u_core/u_data/_313_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/_683_  (.A1(\u_core/u_data/sp [2]),
    .A2(\u_core/u_data/net101 ),
    .ZN(\u_core/u_data/_314_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/_684_  (.A1(\u_core/u_data/net101 ),
    .A2(\u_core/u_data/_313_ ),
    .B(\u_core/u_data/_314_ ),
    .C(\u_core/u_data/_269_ ),
    .ZN(\u_core/u_data/_037_ ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_685_  (.D(\u_core/u_data/_030_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_data/byte_num [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_686_  (.D(\u_core/u_data/_029_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_data/byte_num [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_687_  (.D(\u_core/u_data/_028_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_data/byte_num [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_688_  (.D(\u_core/u_data/_035_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_data/byte_num [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_689_  (.D(\u_core/u_data/_027_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_data/sp [8]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_690_  (.D(\u_core/u_data/_026_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_data/sp [9]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_691_  (.D(\u_core/u_data/_025_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/u_data/sp [10]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_692_  (.D(\u_core/u_data/_024_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_data/sp [11]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_693_  (.D(\u_core/u_data/_023_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_data/sp [12]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_694_  (.D(\u_core/u_data/_021_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/u_data/sp [13]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_695_  (.D(\u_core/u_data/_020_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_data/sp [14]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_696_  (.D(\u_core/u_data/_022_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_data/sp [15]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_697_  (.D(\u_core/u_data/_019_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/u_data/sp [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_698_  (.D(\u_core/u_data/_018_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/u_data/sp [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_699_  (.D(\u_core/u_data/_037_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_data/sp [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_700_  (.D(\u_core/u_data/_036_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_data/sp [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_701_  (.D(\u_core/u_data/_034_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_data/sp [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_702_  (.D(\u_core/u_data/_032_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_data/sp [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_703_  (.D(\u_core/u_data/_031_ ),
    .CLK(clknet_leaf_24_clk_regs),
    .Q(\u_core/u_data/sp [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/_704_  (.D(\u_core/u_data/_033_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_data/sp [7]));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place101  (.I(\u_core/u_data/_260_ ),
    .Z(\u_core/u_data/net101 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place102  (.I(\u_core/u_data/net103 ),
    .Z(\u_core/u_data/net102 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place103  (.I(\u_core/u_data/_191_ ),
    .Z(\u_core/u_data/net103 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place104  (.I(\u_core/u_data/_176_ ),
    .Z(\u_core/u_data/net104 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place115  (.I(\u_core/u_data/_196_ ),
    .Z(\u_core/u_data/net115 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place116  (.I(\u_core/u_data/_195_ ),
    .Z(\u_core/u_data/net116 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place117  (.I(\u_core/u_data/net118 ),
    .Z(\u_core/u_data/net117 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place118  (.I(\u_core/u_data/_185_ ),
    .Z(\u_core/u_data/net118 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place127  (.I(\u_core/u_data/_142_ ),
    .Z(\u_core/u_data/net127 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place130  (.I(\u_core/u_data/_160_ ),
    .Z(\u_core/u_data/net130 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place132  (.I(\u_core/u_data/_003_ ),
    .Z(\u_core/u_data/net132 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place133  (.I(\u_core/u_data/_005_ ),
    .Z(\u_core/u_data/net133 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place154  (.I(\u_core/u_data/_000_ ),
    .Z(\u_core/u_data/net154 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place156  (.I(\u_core/u_data/_007_ ),
    .Z(\u_core/u_data/net156 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place157  (.I(\u_core/u_data/_001_ ),
    .Z(\u_core/u_data/net157 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place158  (.I(\u_core/u_data/_002_ ),
    .Z(\u_core/u_data/net158 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place159  (.I(\u_core/u_data/_004_ ),
    .Z(\u_core/u_data/net159 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place160  (.I(\u_core/u_data/_006_ ),
    .Z(\u_core/u_data/net160 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place161  (.I(\u_core/u_data/_090_ ),
    .Z(\u_core/u_data/net161 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place162  (.I(\u_core/u_data/_088_ ),
    .Z(\u_core/u_data/net162 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place163  (.I(\u_core/u_data/_086_ ),
    .Z(\u_core/u_data/net163 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place164  (.I(\u_core/u_data/_084_ ),
    .Z(\u_core/u_data/net164 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place165  (.I(\u_core/u_data/_143_ ),
    .Z(\u_core/u_data/net165 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place166  (.I(\u_core/u_data/_078_ ),
    .Z(\u_core/u_data/net166 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place167  (.I(\u_core/u_data/_058_ ),
    .Z(\u_core/u_data/net167 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place168  (.I(\u_core/u_data/net170 ),
    .Z(\u_core/u_data/net168 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place169  (.I(\u_core/u_data/net170 ),
    .Z(\u_core/u_data/net169 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place170  (.I(\u_core/u_data/_060_ ),
    .Z(\u_core/u_data/net170 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place171  (.I(\u_core/u_data/net173 ),
    .Z(\u_core/u_data/net171 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_8 \u_core/u_data/place172  (.I(\u_core/u_data/net173 ),
    .Z(\u_core/u_data/net172 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place173  (.I(\u_core/u_data/_040_ ),
    .Z(\u_core/u_data/net173 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place178  (.I(\u_core/u_data/_063_ ),
    .Z(\u_core/u_data/net178 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/place179  (.I(\u_core/u_data/_047_ ),
    .Z(\u_core/u_data/net179 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/rebuffer191  (.I(\u_core/u_data/net173 ),
    .Z(\u_core/u_data/net191 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/rebuffer192  (.I(\u_core/u_data/_039_ ),
    .Z(\u_core/u_data/net192 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/rebuffer193  (.I(\u_core/sp_up ),
    .Z(\u_core/u_data/net193 ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/u_next/_059_  (.A1(\u_core/u_data/u_next/net131 ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_033_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_next/_060_  (.A1(\u_core/u_data/u_next/net131 ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_034_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/u_next/_061_  (.A1(\u_core/u_data/up ),
    .A2(\u_core/u_data/u_next/_033_ ),
    .B(\u_core/u_data/u_next/_034_ ),
    .ZN(\u_core/u_data/u_next/_035_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_062_  (.I(\u_core/u_data/u_next/_035_ ),
    .ZN(\u_core/u_data/u_next/carries [1]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_063_  (.A1(\u_core/u_data/_013_ ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_036_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_064_  (.A1(\u_core/u_data/_013_ ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_037_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/u_next/_065_  (.A1(\u_core/u_data/u_next/_035_ ),
    .A2(\u_core/u_data/u_next/_036_ ),
    .B(\u_core/u_data/u_next/_037_ ),
    .ZN(\u_core/u_data/u_next/carries [2]));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/u_next/_066_  (.A1(\u_core/u_data/_014_ ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_038_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_next/_067_  (.A1(\u_core/u_data/_014_ ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_039_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/u_next/_068_  (.A1(\u_core/u_data/u_next/carries [2]),
    .A2(\u_core/u_data/u_next/_038_ ),
    .B(\u_core/u_data/u_next/_039_ ),
    .ZN(\u_core/u_data/u_next/_040_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_069_  (.I(\u_core/u_data/u_next/_040_ ),
    .ZN(\u_core/u_data/u_next/carries [3]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_070_  (.A1(\u_core/u_data/_015_ ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_041_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_071_  (.A1(\u_core/u_data/_015_ ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_042_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/u_next/_072_  (.A1(\u_core/u_data/u_next/_040_ ),
    .A2(\u_core/u_data/u_next/_041_ ),
    .B(\u_core/u_data/u_next/_042_ ),
    .ZN(\u_core/u_data/u_next/carries [4]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_073_  (.A1(\u_core/u_data/_016_ ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_043_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_074_  (.I(\u_core/u_data/u_next/_043_ ),
    .ZN(\u_core/u_data/u_next/_044_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/u_next/_075_  (.A1(\u_core/u_data/_016_ ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_045_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/u_next/_076_  (.A1(\u_core/u_data/u_next/carries [4]),
    .A2(\u_core/u_data/u_next/_044_ ),
    .B(\u_core/u_data/u_next/_045_ ),
    .ZN(\u_core/u_data/u_next/_046_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_077_  (.I(\u_core/u_data/u_next/_046_ ),
    .ZN(\u_core/u_data/u_next/carries [5]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_078_  (.A1(\u_core/u_data/u_next/net128 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_047_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_079_  (.A1(\u_core/u_data/u_next/net128 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_048_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/u_next/_080_  (.A1(\u_core/u_data/u_next/_046_ ),
    .A2(\u_core/u_data/u_next/_047_ ),
    .B(\u_core/u_data/u_next/_048_ ),
    .ZN(\u_core/u_data/u_next/carries [6]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_081_  (.A1(\u_core/u_data/_009_ ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_049_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/u_next/_082_  (.A1(\u_core/u_data/_009_ ),
    .A2(\u_core/u_data/_017_ ),
    .B(\u_core/u_data/u_next/carries [6]),
    .ZN(\u_core/u_data/u_next/_050_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_083_  (.A1(\u_core/u_data/u_next/_049_ ),
    .A2(\u_core/u_data/u_next/_050_ ),
    .ZN(\u_core/u_data/u_next/carries [7]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_084_  (.A1(\u_core/u_data/u_next/net153 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_051_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_085_  (.A1(\u_core/u_data/_009_ ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_052_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_data/u_next/_086_  (.A1(\u_core/u_data/u_next/_046_ ),
    .A2(\u_core/u_data/u_next/_047_ ),
    .B(\u_core/u_data/u_next/_048_ ),
    .C(\u_core/u_data/u_next/_052_ ),
    .ZN(\u_core/u_data/u_next/_053_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_087_  (.A1(\u_core/u_data/u_next/net153 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_054_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_088_  (.A1(\u_core/u_data/u_next/_049_ ),
    .A2(\u_core/u_data/u_next/_054_ ),
    .ZN(\u_core/u_data/u_next/_055_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_089_  (.A1(\u_core/u_data/u_next/_053_ ),
    .A2(\u_core/u_data/u_next/_055_ ),
    .ZN(\u_core/u_data/u_next/_056_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_090_  (.A1(\u_core/u_data/u_next/_051_ ),
    .A2(\u_core/u_data/u_next/_056_ ),
    .ZN(\u_core/u_data/u_next/carries [8]));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_next/_091_  (.A1(\u_core/u_data/net157 ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_057_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_092_  (.A1(\u_core/u_data/net154 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_058_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/u_next/_093_  (.A1(\u_core/u_data/net154 ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_000_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai221_1 \u_core/u_data/u_next/_094_  (.A1(\u_core/u_data/u_next/net153 ),
    .A2(\u_core/u_data/_017_ ),
    .B1(\u_core/u_data/u_next/_053_ ),
    .B2(\u_core/u_data/u_next/_055_ ),
    .C(\u_core/u_data/u_next/_000_ ),
    .ZN(\u_core/u_data/u_next/_001_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_095_  (.A1(\u_core/u_data/net157 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_002_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/u_next/_096_  (.A1(\u_core/u_data/u_next/_058_ ),
    .A2(\u_core/u_data/u_next/_001_ ),
    .B(\u_core/u_data/u_next/_002_ ),
    .ZN(\u_core/u_data/u_next/_003_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_097_  (.A1(\u_core/u_data/u_next/_057_ ),
    .A2(\u_core/u_data/u_next/_003_ ),
    .ZN(\u_core/u_data/u_next/_004_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_098_  (.I(\u_core/u_data/u_next/_004_ ),
    .ZN(\u_core/u_data/u_next/carries [10]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_099_  (.A1(\u_core/u_data/net132 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_005_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_100_  (.A1(\u_core/u_data/net158 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_006_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_101_  (.I(\u_core/u_data/u_next/_006_ ),
    .ZN(\u_core/u_data/u_next/_007_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/u_next/_102_  (.A1(\u_core/u_data/net158 ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_008_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai31_1 \u_core/u_data/u_next/_103_  (.A1(\u_core/u_data/u_next/_057_ ),
    .A2(\u_core/u_data/u_next/_003_ ),
    .A3(\u_core/u_data/u_next/_007_ ),
    .B(\u_core/u_data/u_next/_008_ ),
    .ZN(\u_core/u_data/u_next/_009_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_104_  (.A1(\u_core/u_data/net132 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_010_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/u_next/_105_  (.A1(\u_core/u_data/u_next/_005_ ),
    .A2(\u_core/u_data/u_next/_009_ ),
    .B(\u_core/u_data/u_next/_010_ ),
    .ZN(\u_core/u_data/u_next/carries [12]));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_data/u_next/_106_  (.A1(\u_core/u_data/net159 ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_011_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_next/_107_  (.A1(\u_core/u_data/u_next/carries [12]),
    .A2(\u_core/u_data/u_next/_011_ ),
    .Z(\u_core/u_data/u_next/_012_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_108_  (.A1(\u_core/u_data/net159 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_013_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_109_  (.A1(\u_core/u_data/net133 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_014_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_110_  (.A1(\u_core/u_data/u_next/_013_ ),
    .A2(\u_core/u_data/u_next/_014_ ),
    .ZN(\u_core/u_data/u_next/_015_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_data/u_next/_111_  (.A1(\u_core/u_data/net133 ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_016_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_data/u_next/_112_  (.A1(\u_core/u_data/u_next/_012_ ),
    .A2(\u_core/u_data/u_next/_015_ ),
    .B(\u_core/u_data/u_next/_016_ ),
    .ZN(\u_core/u_data/u_next/_017_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_113_  (.I(\u_core/u_data/u_next/_017_ ),
    .ZN(\u_core/u_data/u_next/carries [14]));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_data/u_next/_114_  (.A1(\u_core/u_data/net160 ),
    .A2(\u_core/u_data/_017_ ),
    .Z(\u_core/u_data/u_next/_018_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_data/u_next/_115_  (.A1(\u_core/u_data/u_next/_017_ ),
    .A2(\u_core/u_data/u_next/_018_ ),
    .ZN(\u_core/pointer_next [14]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_116_  (.A1(\u_core/u_data/u_next/_058_ ),
    .A2(\u_core/u_data/u_next/_001_ ),
    .ZN(\u_core/u_data/u_next/carries [9]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_117_  (.I(\u_core/u_data/u_next/_009_ ),
    .ZN(\u_core/u_data/u_next/carries [11]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_118_  (.A1(\u_core/u_data/net159 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_019_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_119_  (.I(\u_core/u_data/u_next/_010_ ),
    .ZN(\u_core/u_data/u_next/_020_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_next/_120_  (.A1(\u_core/u_data/u_next/_005_ ),
    .A2(\u_core/u_data/u_next/_020_ ),
    .A3(\u_core/u_data/u_next/_011_ ),
    .ZN(\u_core/u_data/u_next/_021_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai221_1 \u_core/u_data/u_next/_121_  (.A1(\u_core/u_data/u_next/_005_ ),
    .A2(\u_core/u_data/u_next/_019_ ),
    .B1(\u_core/u_data/u_next/_021_ ),
    .B2(\u_core/u_data/u_next/_009_ ),
    .C(\u_core/u_data/u_next/_013_ ),
    .ZN(\u_core/u_data/u_next/carries [13]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_122_  (.A1(\u_core/u_data/u_next/_016_ ),
    .A2(\u_core/u_data/u_next/_014_ ),
    .ZN(\u_core/u_data/u_next/_022_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_data/u_next/_123_  (.A1(\u_core/u_data/u_next/carries [13]),
    .A2(\u_core/u_data/u_next/_022_ ),
    .ZN(\u_core/pointer_next [13]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_124_  (.A1(\u_core/u_data/u_next/carries [12]),
    .A2(\u_core/u_data/u_next/_011_ ),
    .ZN(\u_core/u_data/u_next/_023_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_125_  (.A1(\u_core/u_data/u_next/_012_ ),
    .A2(\u_core/u_data/u_next/_023_ ),
    .ZN(\u_core/pointer_next [12]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_data/u_next/_126_  (.A1(\u_core/u_data/net132 ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/u_next/_009_ ),
    .ZN(\u_core/pointer_next [11]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_127_  (.A1(\u_core/u_data/u_next/_006_ ),
    .A2(\u_core/u_data/u_next/_008_ ),
    .ZN(\u_core/u_data/u_next/_024_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_data/u_next/_128_  (.A1(\u_core/u_data/u_next/_004_ ),
    .A2(\u_core/u_data/u_next/_024_ ),
    .Z(\u_core/pointer_next [10]));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_data/u_next/_129_  (.A1(\u_core/u_data/net157 ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/u_next/carries [9]),
    .Z(\u_core/pointer_next [9]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_130_  (.A1(\u_core/u_data/u_next/_058_ ),
    .A2(\u_core/u_data/u_next/_000_ ),
    .ZN(\u_core/u_data/u_next/_025_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_data/u_next/_131_  (.A1(\u_core/u_data/u_next/carries [8]),
    .A2(\u_core/u_data/u_next/_025_ ),
    .ZN(\u_core/pointer_next [8]));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_data/u_next/_132_  (.A1(\u_core/u_data/u_next/net153 ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/u_next/carries [7]),
    .Z(\u_core/pointer_next [7]));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_data/u_next/_133_  (.A1(\u_core/u_data/_009_ ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/u_next/carries [6]),
    .Z(\u_core/pointer_next [6]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_data/u_next/_134_  (.A1(\u_core/u_data/u_next/net128 ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/u_next/_046_ ),
    .ZN(\u_core/pointer_next [5]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_next/_135_  (.A1(\u_core/u_data/u_next/_043_ ),
    .A2(\u_core/u_data/u_next/_045_ ),
    .ZN(\u_core/u_data/u_next/_026_ ));
 gf180mcu_fd_sc_mcu9t5v0__xnor2_1 \u_core/u_data/u_next/_136_  (.A1(\u_core/u_data/u_next/carries [4]),
    .A2(\u_core/u_data/u_next/_026_ ),
    .ZN(\u_core/pointer_next [4]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_data/u_next/_137_  (.A1(\u_core/u_data/_015_ ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/u_next/_040_ ),
    .ZN(\u_core/pointer_next [3]));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_data/u_next/_138_  (.A1(\u_core/u_data/_014_ ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/u_next/carries [2]),
    .Z(\u_core/pointer_next [2]));
 gf180mcu_fd_sc_mcu9t5v0__xnor3_1 \u_core/u_data/u_next/_139_  (.A1(\u_core/u_data/_013_ ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/u_next/_035_ ),
    .ZN(\u_core/pointer_next [1]));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_data/u_next/_140_  (.A1(\u_core/u_data/u_next/net131 ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/up ),
    .Z(\u_core/pointer_next [0]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_141_  (.A1(\u_core/u_data/net160 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_027_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_next/_142_  (.I(\u_core/u_data/u_next/_014_ ),
    .ZN(\u_core/u_data/u_next/_028_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_data/u_next/_143_  (.A1(\u_core/u_data/net160 ),
    .A2(\u_core/u_data/_017_ ),
    .B1(\u_core/u_data/u_next/_016_ ),
    .B2(\u_core/u_data/u_next/carries [13]),
    .C(\u_core/u_data/u_next/_028_ ),
    .ZN(\u_core/u_data/u_next/_029_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_144_  (.A1(\u_core/u_data/u_next/_027_ ),
    .A2(\u_core/u_data/u_next/_029_ ),
    .ZN(\u_core/u_data/u_next/carries [15]));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_data/u_next/_145_  (.A1(\u_core/u_data/u_next/_012_ ),
    .A2(\u_core/u_data/u_next/_015_ ),
    .B(\u_core/u_data/u_next/_018_ ),
    .C(\u_core/u_data/u_next/_016_ ),
    .ZN(\u_core/u_data/u_next/_030_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_next/_146_  (.A1(\u_core/u_data/net160 ),
    .A2(\u_core/u_data/_017_ ),
    .B1(\u_core/u_data/net156 ),
    .B2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_031_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_next/_147_  (.A1(\u_core/u_data/net156 ),
    .A2(\u_core/u_data/_017_ ),
    .ZN(\u_core/u_data/u_next/_032_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_data/u_next/_148_  (.A1(\u_core/u_data/u_next/_030_ ),
    .A2(\u_core/u_data/u_next/_031_ ),
    .B(\u_core/u_data/u_next/_032_ ),
    .ZN(\u_core/u_data/u_next/cout ));
 gf180mcu_fd_sc_mcu9t5v0__xor3_1 \u_core/u_data/u_next/_149_  (.A1(\u_core/u_data/net156 ),
    .A2(\u_core/u_data/_017_ ),
    .A3(\u_core/u_data/u_next/carries [15]),
    .Z(\u_core/pointer_next [15]));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_next/place128  (.I(\u_core/u_data/_008_ ),
    .Z(\u_core/u_data/u_next/net128 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_next/place131  (.I(\u_core/u_data/_012_ ),
    .Z(\u_core/u_data/u_next/net131 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_next/place153  (.I(\u_core/u_data/_010_ ),
    .Z(\u_core/u_data/u_next/net153 ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_data/u_ram/_0457_  (.A1(io_addr_4152),
    .A2(io_addr_3),
    .A3(io_addr_2151),
    .ZN(\u_core/u_data/u_ram/_0256_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0463_  (.I0(\u_core/u_data/u_ram/mem[0] [6]),
    .I1(\u_core/u_data/u_ram/mem[2] [6]),
    .I2(\u_core/u_data/u_ram/mem[1] [6]),
    .I3(\u_core/u_data/u_ram/mem[3] [6]),
    .S0(\u_core/u_data/u_ram/net149 ),
    .S1(\u_core/u_data/u_ram/net141 ),
    .Z(\u_core/u_data/u_ram/_0262_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 \u_core/u_data/u_ram/_0464_  (.I(io_addr_3),
    .ZN(\u_core/u_data/u_ram/_0263_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_2 \u_core/u_data/u_ram/_0465_  (.A1(io_addr_4152),
    .A2(\u_core/u_data/u_ram/_0263_ ),
    .A3(io_addr_2151),
    .Z(\u_core/u_data/u_ram/_0264_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0469_  (.I0(\u_core/u_data/u_ram/mem[20] [6]),
    .I1(\u_core/u_data/u_ram/mem[22] [6]),
    .I2(\u_core/u_data/u_ram/mem[21] [6]),
    .I3(\u_core/u_data/u_ram/mem[23] [6]),
    .S0(\u_core/u_data/u_ram/net146 ),
    .S1(\u_core/u_data/u_ram/net138 ),
    .Z(\u_core/u_data/u_ram/_0268_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0470_  (.A1(\u_core/u_data/u_ram/net126 ),
    .A2(\u_core/u_data/u_ram/_0262_ ),
    .B1(\u_core/u_data/u_ram/net113 ),
    .B2(\u_core/u_data/u_ram/_0268_ ),
    .ZN(\u_core/u_data/u_ram/_0269_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_2 \u_core/u_data/u_ram/_0471_  (.I(net61),
    .ZN(\u_core/u_data/u_ram/_0270_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_2 \u_core/u_data/u_ram/_0472_  (.A1(\u_core/u_data/u_ram/_0270_ ),
    .A2(\u_core/u_data/u_ram/_0263_ ),
    .A3(io_addr_2151),
    .ZN(\u_core/u_data/u_ram/_0271_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0476_  (.I0(\u_core/u_data/u_ram/mem[24] [6]),
    .I1(\u_core/u_data/u_ram/mem[26] [6]),
    .I2(\u_core/u_data/u_ram/mem[25] [6]),
    .I3(\u_core/u_data/u_ram/mem[27] [6]),
    .S0(net188),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0275_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_data/u_ram/_0477_  (.A1(io_addr_4152),
    .A2(io_addr_3),
    .A3(io_addr_2151),
    .Z(\u_core/u_data/u_ram/_0276_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0481_  (.I0(\u_core/u_data/u_ram/mem[28] [6]),
    .I1(\u_core/u_data/u_ram/mem[30] [6]),
    .I2(\u_core/u_data/u_ram/mem[29] [6]),
    .I3(\u_core/u_data/u_ram/mem[31] [6]),
    .S0(net190),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0280_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_data/u_ram/_0482_  (.A1(\u_core/u_data/u_ram/_0270_ ),
    .A2(io_addr_3),
    .A3(io_addr_2151),
    .ZN(\u_core/u_data/u_ram/_0281_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0484_  (.I0(\u_core/u_data/u_ram/mem[16] [6]),
    .I1(\u_core/u_data/u_ram/mem[18] [6]),
    .I2(\u_core/u_data/u_ram/mem[17] [6]),
    .I3(\u_core/u_data/u_ram/mem[19] [6]),
    .S0(net190),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0283_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_2 \u_core/u_data/u_ram/_0485_  (.A1(\u_core/u_data/u_ram/net112 ),
    .A2(\u_core/u_data/u_ram/_0275_ ),
    .B1(\u_core/u_data/u_ram/net124 ),
    .B2(\u_core/u_data/u_ram/_0280_ ),
    .C1(\u_core/u_data/u_ram/net110 ),
    .C2(\u_core/u_data/u_ram/_0283_ ),
    .ZN(\u_core/u_data/u_ram/_0284_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_2 \u_core/u_data/u_ram/_0486_  (.A1(\u_core/u_data/u_ram/_0270_ ),
    .A2(\u_core/u_data/u_ram/_0263_ ),
    .A3(net195),
    .Z(\u_core/u_data/u_ram/_0285_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0488_  (.I0(\u_core/u_data/u_ram/mem[4] [6]),
    .I1(\u_core/u_data/u_ram/mem[6] [6]),
    .I2(\u_core/u_data/u_ram/mem[5] [6]),
    .I3(\u_core/u_data/u_ram/mem[7] [6]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0287_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_data/u_ram/_0489_  (.A1(io_addr_4152),
    .A2(\u_core/u_data/u_ram/_0263_ ),
    .A3(io_addr_2151),
    .ZN(\u_core/u_data/u_ram/_0288_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0491_  (.I0(\u_core/u_data/u_ram/mem[8] [6]),
    .I1(\u_core/u_data/u_ram/mem[10] [6]),
    .I2(\u_core/u_data/u_ram/mem[9] [6]),
    .I3(\u_core/u_data/u_ram/mem[11] [6]),
    .S0(net188),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0290_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_2 \u_core/u_data/u_ram/_0492_  (.A1(\u_core/u_data/u_ram/_0270_ ),
    .A2(io_addr_3),
    .A3(net195),
    .Z(\u_core/u_data/u_ram/_0291_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0494_  (.I0(\u_core/u_data/u_ram/mem[12] [6]),
    .I1(\u_core/u_data/u_ram/mem[14] [6]),
    .I2(\u_core/u_data/u_ram/mem[13] [6]),
    .I3(\u_core/u_data/u_ram/mem[15] [6]),
    .S0(net189),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0293_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/u_ram/_0495_  (.A1(\u_core/u_data/u_ram/net107 ),
    .A2(\u_core/u_data/u_ram/_0287_ ),
    .B1(\u_core/u_data/u_ram/net106 ),
    .B2(\u_core/u_data/u_ram/_0290_ ),
    .C1(\u_core/u_data/u_ram/net105 ),
    .C2(\u_core/u_data/u_ram/_0293_ ),
    .ZN(\u_core/u_data/u_ram/_0294_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0496_  (.A1(\u_core/u_data/u_ram/_0269_ ),
    .A2(\u_core/u_data/u_ram/_0284_ ),
    .A3(\u_core/u_data/u_ram/_0294_ ),
    .ZN(\u_core/u_data/ram_rdata [6]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0497_  (.I0(\u_core/u_data/u_ram/mem[16] [5]),
    .I1(\u_core/u_data/u_ram/mem[18] [5]),
    .I2(\u_core/u_data/u_ram/mem[17] [5]),
    .I3(\u_core/u_data/u_ram/mem[19] [5]),
    .S0(net189),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0295_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0500_  (.I0(\u_core/u_data/u_ram/mem[24] [5]),
    .I1(\u_core/u_data/u_ram/mem[26] [5]),
    .I2(\u_core/u_data/u_ram/mem[25] [5]),
    .I3(\u_core/u_data/u_ram/mem[27] [5]),
    .S0(io_addr_1150),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0298_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0501_  (.A1(\u_core/u_data/u_ram/_0295_ ),
    .A2(\u_core/u_data/u_ram/net110 ),
    .B1(\u_core/u_data/u_ram/_0298_ ),
    .B2(\u_core/u_data/u_ram/net112 ),
    .ZN(\u_core/u_data/u_ram/_0299_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0502_  (.I0(\u_core/u_data/u_ram/mem[8] [5]),
    .I1(\u_core/u_data/u_ram/mem[10] [5]),
    .I2(\u_core/u_data/u_ram/mem[9] [5]),
    .I3(\u_core/u_data/u_ram/mem[11] [5]),
    .S0(net189),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0300_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0503_  (.I0(\u_core/u_data/u_ram/mem[12] [5]),
    .I1(\u_core/u_data/u_ram/mem[14] [5]),
    .I2(\u_core/u_data/u_ram/mem[13] [5]),
    .I3(\u_core/u_data/u_ram/mem[15] [5]),
    .S0(net188),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0301_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0504_  (.A1(\u_core/u_data/u_ram/net106 ),
    .A2(\u_core/u_data/u_ram/_0300_ ),
    .B1(\u_core/u_data/u_ram/_0301_ ),
    .B2(\u_core/u_data/u_ram/net105 ),
    .ZN(\u_core/u_data/u_ram/_0302_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0505_  (.I0(\u_core/u_data/u_ram/mem[28] [5]),
    .I1(\u_core/u_data/u_ram/mem[30] [5]),
    .I2(\u_core/u_data/u_ram/mem[29] [5]),
    .I3(\u_core/u_data/u_ram/mem[31] [5]),
    .S0(io_addr_1150),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0303_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0508_  (.I0(\u_core/u_data/u_ram/mem[0] [5]),
    .I1(\u_core/u_data/u_ram/mem[2] [5]),
    .I2(\u_core/u_data/u_ram/mem[1] [5]),
    .I3(\u_core/u_data/u_ram/mem[3] [5]),
    .S0(io_addr_1150),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0306_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_2 \u_core/u_data/u_ram/_0509_  (.A1(\u_core/u_data/u_ram/net124 ),
    .A2(\u_core/u_data/u_ram/_0303_ ),
    .B1(\u_core/u_data/u_ram/_0306_ ),
    .B2(\u_core/u_data/u_ram/net126 ),
    .ZN(\u_core/u_data/u_ram/_0307_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0510_  (.I0(\u_core/u_data/u_ram/mem[20] [5]),
    .I1(\u_core/u_data/u_ram/mem[22] [5]),
    .I2(\u_core/u_data/u_ram/mem[21] [5]),
    .I3(\u_core/u_data/u_ram/mem[23] [5]),
    .S0(net189),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0308_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0511_  (.I0(\u_core/u_data/u_ram/mem[4] [5]),
    .I1(\u_core/u_data/u_ram/mem[6] [5]),
    .I2(\u_core/u_data/u_ram/mem[5] [5]),
    .I3(\u_core/u_data/u_ram/mem[7] [5]),
    .S0(net188),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0309_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0512_  (.A1(\u_core/u_data/u_ram/_0264_ ),
    .A2(\u_core/u_data/u_ram/_0308_ ),
    .B1(\u_core/u_data/u_ram/_0309_ ),
    .B2(\u_core/u_data/u_ram/_0285_ ),
    .ZN(\u_core/u_data/u_ram/_0310_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/u_ram/_0513_  (.A1(\u_core/u_data/u_ram/_0307_ ),
    .A2(\u_core/u_data/u_ram/_0299_ ),
    .A3(\u_core/u_data/u_ram/_0302_ ),
    .A4(\u_core/u_data/u_ram/_0310_ ),
    .ZN(\u_core/u_data/ram_rdata [5]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0514_  (.I0(\u_core/u_data/u_ram/mem[8] [4]),
    .I1(\u_core/u_data/u_ram/mem[10] [4]),
    .I2(\u_core/u_data/u_ram/mem[9] [4]),
    .I3(\u_core/u_data/u_ram/mem[11] [4]),
    .S0(\u_core/u_data/u_ram/net149 ),
    .S1(\u_core/u_data/u_ram/net141 ),
    .Z(\u_core/u_data/u_ram/_0311_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0515_  (.I0(\u_core/u_data/u_ram/mem[16] [4]),
    .I1(\u_core/u_data/u_ram/mem[18] [4]),
    .I2(\u_core/u_data/u_ram/mem[17] [4]),
    .I3(\u_core/u_data/u_ram/mem[19] [4]),
    .S0(\u_core/u_data/u_ram/net148 ),
    .S1(\u_core/u_data/u_ram/net140 ),
    .Z(\u_core/u_data/u_ram/_0312_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0516_  (.A1(\u_core/u_data/u_ram/net106 ),
    .A2(\u_core/u_data/u_ram/_0311_ ),
    .B1(\u_core/u_data/u_ram/_0312_ ),
    .B2(\u_core/u_data/u_ram/net109 ),
    .ZN(\u_core/u_data/u_ram/_0313_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0517_  (.I0(\u_core/u_data/u_ram/mem[0] [4]),
    .I1(\u_core/u_data/u_ram/mem[2] [4]),
    .I2(\u_core/u_data/u_ram/mem[1] [4]),
    .I3(\u_core/u_data/u_ram/mem[3] [4]),
    .S0(net188),
    .S1(\u_core/u_data/u_ram/net142 ),
    .Z(\u_core/u_data/u_ram/_0314_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0518_  (.I0(\u_core/u_data/u_ram/mem[28] [4]),
    .I1(\u_core/u_data/u_ram/mem[30] [4]),
    .I2(\u_core/u_data/u_ram/mem[29] [4]),
    .I3(\u_core/u_data/u_ram/mem[31] [4]),
    .S0(net188),
    .S1(\u_core/u_data/u_ram/net142 ),
    .Z(\u_core/u_data/u_ram/_0315_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0519_  (.I0(\u_core/u_data/u_ram/mem[12] [4]),
    .I1(\u_core/u_data/u_ram/mem[14] [4]),
    .I2(\u_core/u_data/u_ram/mem[13] [4]),
    .I3(\u_core/u_data/u_ram/mem[15] [4]),
    .S0(net188),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0316_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/u_ram/_0520_  (.A1(\u_core/u_data/u_ram/net126 ),
    .A2(\u_core/u_data/u_ram/_0314_ ),
    .B1(\u_core/u_data/u_ram/_0315_ ),
    .B2(\u_core/u_data/u_ram/net124 ),
    .C1(\u_core/u_data/u_ram/_0316_ ),
    .C2(\u_core/u_data/u_ram/net105 ),
    .ZN(\u_core/u_data/u_ram/_0317_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0521_  (.I0(\u_core/u_data/u_ram/mem[20] [4]),
    .I1(\u_core/u_data/u_ram/mem[22] [4]),
    .I2(\u_core/u_data/u_ram/mem[21] [4]),
    .I3(\u_core/u_data/u_ram/mem[23] [4]),
    .S0(\u_core/u_data/u_ram/net146 ),
    .S1(\u_core/u_data/u_ram/net138 ),
    .Z(\u_core/u_data/u_ram/_0318_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_2 \u_core/u_data/u_ram/_0522_  (.I0(\u_core/u_data/u_ram/mem[24] [4]),
    .I1(\u_core/u_data/u_ram/mem[26] [4]),
    .I2(\u_core/u_data/u_ram/mem[25] [4]),
    .I3(\u_core/u_data/u_ram/mem[27] [4]),
    .S0(\u_core/u_data/u_ram/net146 ),
    .S1(\u_core/u_data/u_ram/net138 ),
    .Z(\u_core/u_data/u_ram/_0319_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0523_  (.I0(\u_core/u_data/u_ram/mem[4] [4]),
    .I1(\u_core/u_data/u_ram/mem[6] [4]),
    .I2(\u_core/u_data/u_ram/mem[5] [4]),
    .I3(\u_core/u_data/u_ram/mem[7] [4]),
    .S0(net188),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0320_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/u_ram/_0524_  (.A1(\u_core/u_data/u_ram/net113 ),
    .A2(\u_core/u_data/u_ram/_0318_ ),
    .B1(\u_core/u_data/u_ram/net112 ),
    .B2(\u_core/u_data/u_ram/_0319_ ),
    .C1(\u_core/u_data/u_ram/_0285_ ),
    .C2(\u_core/u_data/u_ram/_0320_ ),
    .ZN(\u_core/u_data/u_ram/_0321_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0525_  (.A1(\u_core/u_data/u_ram/_0313_ ),
    .A2(\u_core/u_data/u_ram/_0317_ ),
    .A3(\u_core/u_data/u_ram/_0321_ ),
    .ZN(\u_core/u_data/ram_rdata [4]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0526_  (.I0(\u_core/u_data/u_ram/mem[28] [3]),
    .I1(\u_core/u_data/u_ram/mem[30] [3]),
    .I2(\u_core/u_data/u_ram/mem[29] [3]),
    .I3(\u_core/u_data/u_ram/mem[31] [3]),
    .S0(\u_core/u_data/u_ram/net149 ),
    .S1(\u_core/u_data/u_ram/net141 ),
    .Z(\u_core/u_data/u_ram/_0322_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0527_  (.I0(\u_core/u_data/u_ram/mem[0] [3]),
    .I1(\u_core/u_data/u_ram/mem[2] [3]),
    .I2(\u_core/u_data/u_ram/mem[1] [3]),
    .I3(\u_core/u_data/u_ram/mem[3] [3]),
    .S0(\u_core/u_data/u_ram/net149 ),
    .S1(\u_core/u_data/u_ram/net141 ),
    .Z(\u_core/u_data/u_ram/_0323_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0528_  (.A1(\u_core/u_data/u_ram/net123 ),
    .A2(\u_core/u_data/u_ram/_0322_ ),
    .B1(\u_core/u_data/u_ram/_0323_ ),
    .B2(\u_core/u_data/u_ram/net125 ),
    .ZN(\u_core/u_data/u_ram/_0324_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0529_  (.I0(\u_core/u_data/u_ram/mem[24] [3]),
    .I1(\u_core/u_data/u_ram/mem[26] [3]),
    .I2(\u_core/u_data/u_ram/mem[25] [3]),
    .I3(\u_core/u_data/u_ram/mem[27] [3]),
    .S0(\u_core/u_data/u_ram/net146 ),
    .S1(\u_core/u_data/u_ram/net138 ),
    .Z(\u_core/u_data/u_ram/_0325_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0530_  (.I0(\u_core/u_data/u_ram/mem[8] [3]),
    .I1(\u_core/u_data/u_ram/mem[10] [3]),
    .I2(\u_core/u_data/u_ram/mem[9] [3]),
    .I3(\u_core/u_data/u_ram/mem[11] [3]),
    .S0(\u_core/u_data/u_ram/net147 ),
    .S1(\u_core/u_data/u_ram/net139 ),
    .Z(\u_core/u_data/u_ram/_0326_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0531_  (.I0(\u_core/u_data/u_ram/mem[4] [3]),
    .I1(\u_core/u_data/u_ram/mem[6] [3]),
    .I2(\u_core/u_data/u_ram/mem[5] [3]),
    .I3(\u_core/u_data/u_ram/mem[7] [3]),
    .S0(net188),
    .S1(\u_core/u_data/u_ram/net139 ),
    .Z(\u_core/u_data/u_ram/_0327_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/u_ram/_0532_  (.A1(\u_core/u_data/u_ram/net111 ),
    .A2(\u_core/u_data/u_ram/_0325_ ),
    .B1(\u_core/u_data/u_ram/_0326_ ),
    .B2(\u_core/u_data/u_ram/net106 ),
    .C1(\u_core/u_data/u_ram/_0327_ ),
    .C2(\u_core/u_data/u_ram/_0285_ ),
    .ZN(\u_core/u_data/u_ram/_0328_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0533_  (.I0(\u_core/u_data/u_ram/mem[16] [3]),
    .I1(\u_core/u_data/u_ram/mem[18] [3]),
    .I2(\u_core/u_data/u_ram/mem[17] [3]),
    .I3(\u_core/u_data/u_ram/mem[19] [3]),
    .S0(net188),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0329_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0534_  (.I0(\u_core/u_data/u_ram/mem[12] [3]),
    .I1(\u_core/u_data/u_ram/mem[14] [3]),
    .I2(\u_core/u_data/u_ram/mem[13] [3]),
    .I3(\u_core/u_data/u_ram/mem[15] [3]),
    .S0(net188),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0330_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_2 \u_core/u_data/u_ram/_0535_  (.I0(\u_core/u_data/u_ram/mem[20] [3]),
    .I1(\u_core/u_data/u_ram/mem[22] [3]),
    .I2(\u_core/u_data/u_ram/mem[21] [3]),
    .I3(\u_core/u_data/u_ram/mem[23] [3]),
    .S0(\u_core/u_data/u_ram/net146 ),
    .S1(\u_core/u_data/u_ram/net138 ),
    .Z(\u_core/u_data/u_ram/_0331_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/u_ram/_0536_  (.A1(\u_core/u_data/u_ram/net108 ),
    .A2(\u_core/u_data/u_ram/_0329_ ),
    .B1(\u_core/u_data/u_ram/_0330_ ),
    .B2(\u_core/u_data/u_ram/net105 ),
    .C1(\u_core/u_data/u_ram/_0264_ ),
    .C2(\u_core/u_data/u_ram/_0331_ ),
    .ZN(\u_core/u_data/u_ram/_0332_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0537_  (.A1(\u_core/u_data/u_ram/_0324_ ),
    .A2(\u_core/u_data/u_ram/_0328_ ),
    .A3(\u_core/u_data/u_ram/_0332_ ),
    .ZN(\u_core/u_data/ram_rdata [3]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0538_  (.I0(\u_core/u_data/u_ram/mem[16] [2]),
    .I1(\u_core/u_data/u_ram/mem[18] [2]),
    .I2(\u_core/u_data/u_ram/mem[17] [2]),
    .I3(\u_core/u_data/u_ram/mem[19] [2]),
    .S0(\u_core/u_data/u_ram/net148 ),
    .S1(\u_core/u_data/u_ram/net140 ),
    .Z(\u_core/u_data/u_ram/_0333_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0539_  (.I0(\u_core/u_data/u_ram/mem[20] [2]),
    .I1(\u_core/u_data/u_ram/mem[22] [2]),
    .I2(\u_core/u_data/u_ram/mem[21] [2]),
    .I3(\u_core/u_data/u_ram/mem[23] [2]),
    .S0(\u_core/u_data/u_ram/net146 ),
    .S1(\u_core/u_data/u_ram/net138 ),
    .Z(\u_core/u_data/u_ram/_0334_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0540_  (.A1(\u_core/u_data/u_ram/net108 ),
    .A2(\u_core/u_data/u_ram/_0333_ ),
    .B1(\u_core/u_data/u_ram/_0334_ ),
    .B2(\u_core/u_data/u_ram/net113 ),
    .ZN(\u_core/u_data/u_ram/_0335_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0541_  (.I0(\u_core/u_data/u_ram/mem[24] [2]),
    .I1(\u_core/u_data/u_ram/mem[26] [2]),
    .I2(\u_core/u_data/u_ram/mem[25] [2]),
    .I3(\u_core/u_data/u_ram/mem[27] [2]),
    .S0(\u_core/u_data/u_ram/net147 ),
    .S1(\u_core/u_data/u_ram/net139 ),
    .Z(\u_core/u_data/u_ram/_0336_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0542_  (.I0(\u_core/u_data/u_ram/mem[12] [2]),
    .I1(\u_core/u_data/u_ram/mem[14] [2]),
    .I2(\u_core/u_data/u_ram/mem[13] [2]),
    .I3(\u_core/u_data/u_ram/mem[15] [2]),
    .S0(\u_core/net144 ),
    .S1(\u_core/net137 ),
    .Z(\u_core/u_data/u_ram/_0337_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0543_  (.A1(\u_core/u_data/u_ram/net111 ),
    .A2(\u_core/u_data/u_ram/_0336_ ),
    .B1(\u_core/u_data/u_ram/_0337_ ),
    .B2(\u_core/u_data/u_ram/net105 ),
    .ZN(\u_core/u_data/u_ram/_0338_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0544_  (.I0(\u_core/u_data/u_ram/mem[28] [2]),
    .I1(\u_core/u_data/u_ram/mem[30] [2]),
    .I2(\u_core/u_data/u_ram/mem[29] [2]),
    .I3(\u_core/u_data/u_ram/mem[31] [2]),
    .S0(\u_core/u_data/u_ram/net149 ),
    .S1(\u_core/u_data/u_ram/net141 ),
    .Z(\u_core/u_data/u_ram/_0339_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0545_  (.I0(\u_core/u_data/u_ram/mem[8] [2]),
    .I1(\u_core/u_data/u_ram/mem[10] [2]),
    .I2(\u_core/u_data/u_ram/mem[9] [2]),
    .I3(\u_core/u_data/u_ram/mem[11] [2]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0340_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0546_  (.A1(\u_core/u_data/u_ram/net123 ),
    .A2(\u_core/u_data/u_ram/_0339_ ),
    .B1(\u_core/u_data/u_ram/_0340_ ),
    .B2(\u_core/u_data/u_ram/net106 ),
    .ZN(\u_core/u_data/u_ram/_0341_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0547_  (.I0(\u_core/u_data/u_ram/mem[0] [2]),
    .I1(\u_core/u_data/u_ram/mem[2] [2]),
    .I2(\u_core/u_data/u_ram/mem[1] [2]),
    .I3(\u_core/u_data/u_ram/mem[3] [2]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0342_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0548_  (.I0(\u_core/u_data/u_ram/mem[4] [2]),
    .I1(\u_core/u_data/u_ram/mem[6] [2]),
    .I2(\u_core/u_data/u_ram/mem[5] [2]),
    .I3(\u_core/u_data/u_ram/mem[7] [2]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0343_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0549_  (.A1(\u_core/u_data/u_ram/net126 ),
    .A2(\u_core/u_data/u_ram/_0342_ ),
    .B1(\u_core/u_data/u_ram/_0343_ ),
    .B2(\u_core/u_data/u_ram/net107 ),
    .ZN(\u_core/u_data/u_ram/_0344_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/u_ram/_0550_  (.A1(\u_core/u_data/u_ram/_0335_ ),
    .A2(\u_core/u_data/u_ram/_0338_ ),
    .A3(\u_core/u_data/u_ram/_0341_ ),
    .A4(\u_core/u_data/u_ram/_0344_ ),
    .ZN(\u_core/u_data/ram_rdata [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0551_  (.I0(\u_core/u_data/u_ram/mem[0] [1]),
    .I1(\u_core/u_data/u_ram/mem[2] [1]),
    .I2(\u_core/u_data/u_ram/mem[1] [1]),
    .I3(\u_core/u_data/u_ram/mem[3] [1]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0345_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0552_  (.I0(\u_core/u_data/u_ram/mem[8] [1]),
    .I1(\u_core/u_data/u_ram/mem[10] [1]),
    .I2(\u_core/u_data/u_ram/mem[9] [1]),
    .I3(\u_core/u_data/u_ram/mem[11] [1]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0346_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0553_  (.A1(\u_core/u_data/u_ram/net126 ),
    .A2(\u_core/u_data/u_ram/_0345_ ),
    .B1(\u_core/u_data/u_ram/_0346_ ),
    .B2(\u_core/u_data/u_ram/net106 ),
    .ZN(\u_core/u_data/u_ram/_0347_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0554_  (.I0(\u_core/u_data/u_ram/mem[28] [1]),
    .I1(\u_core/u_data/u_ram/mem[30] [1]),
    .I2(\u_core/u_data/u_ram/mem[29] [1]),
    .I3(\u_core/u_data/u_ram/mem[31] [1]),
    .S0(\u_core/u_data/u_ram/net148 ),
    .S1(\u_core/u_data/u_ram/net140 ),
    .Z(\u_core/u_data/u_ram/_0348_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0555_  (.I0(\u_core/u_data/u_ram/mem[16] [1]),
    .I1(\u_core/u_data/u_ram/mem[18] [1]),
    .I2(\u_core/u_data/u_ram/mem[17] [1]),
    .I3(\u_core/u_data/u_ram/mem[19] [1]),
    .S0(net188),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0349_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0556_  (.I0(\u_core/u_data/u_ram/mem[24] [1]),
    .I1(\u_core/u_data/u_ram/mem[26] [1]),
    .I2(\u_core/u_data/u_ram/mem[25] [1]),
    .I3(\u_core/u_data/u_ram/mem[27] [1]),
    .S0(net189),
    .S1(io_addr_0143),
    .Z(\u_core/u_data/u_ram/_0350_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_2 \u_core/u_data/u_ram/_0557_  (.A1(\u_core/u_data/u_ram/net124 ),
    .A2(\u_core/u_data/u_ram/_0348_ ),
    .B1(\u_core/u_data/u_ram/_0349_ ),
    .B2(\u_core/u_data/u_ram/net110 ),
    .C1(\u_core/u_data/u_ram/_0350_ ),
    .C2(\u_core/u_data/u_ram/net112 ),
    .ZN(\u_core/u_data/u_ram/_0351_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0558_  (.I0(\u_core/u_data/u_ram/mem[4] [1]),
    .I1(\u_core/u_data/u_ram/mem[6] [1]),
    .I2(\u_core/u_data/u_ram/mem[5] [1]),
    .I3(\u_core/u_data/u_ram/mem[7] [1]),
    .S0(\u_core/net144 ),
    .S1(net194),
    .Z(\u_core/u_data/u_ram/_0352_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0559_  (.I0(\u_core/u_data/u_ram/mem[12] [1]),
    .I1(\u_core/u_data/u_ram/mem[14] [1]),
    .I2(\u_core/u_data/u_ram/mem[13] [1]),
    .I3(\u_core/u_data/u_ram/mem[15] [1]),
    .S0(\u_core/net144 ),
    .S1(\u_core/net137 ),
    .Z(\u_core/u_data/u_ram/_0353_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0560_  (.I0(\u_core/u_data/u_ram/mem[20] [1]),
    .I1(\u_core/u_data/u_ram/mem[22] [1]),
    .I2(\u_core/u_data/u_ram/mem[21] [1]),
    .I3(\u_core/u_data/u_ram/mem[23] [1]),
    .S0(\u_core/u_data/u_ram/net146 ),
    .S1(\u_core/u_data/u_ram/net138 ),
    .Z(\u_core/u_data/u_ram/_0354_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi222_1 \u_core/u_data/u_ram/_0561_  (.A1(\u_core/u_data/u_ram/net107 ),
    .A2(\u_core/u_data/u_ram/_0352_ ),
    .B1(\u_core/u_data/u_ram/_0353_ ),
    .B2(\u_core/u_data/u_ram/net105 ),
    .C1(\u_core/u_data/u_ram/_0354_ ),
    .C2(\u_core/u_data/u_ram/_0264_ ),
    .ZN(\u_core/u_data/u_ram/_0355_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0562_  (.A1(\u_core/u_data/u_ram/_0347_ ),
    .A2(\u_core/u_data/u_ram/_0351_ ),
    .A3(\u_core/u_data/u_ram/_0355_ ),
    .ZN(\u_core/u_data/ram_rdata [1]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0563_  (.I0(\u_core/u_data/u_ram/mem[28] [0]),
    .I1(\u_core/u_data/u_ram/mem[30] [0]),
    .I2(\u_core/u_data/u_ram/mem[29] [0]),
    .I3(\u_core/u_data/u_ram/mem[31] [0]),
    .S0(\u_core/u_data/u_ram/net149 ),
    .S1(\u_core/u_data/u_ram/net141 ),
    .Z(\u_core/u_data/u_ram/_0356_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_2 \u_core/u_data/u_ram/_0564_  (.I0(\u_core/u_data/u_ram/mem[0] [0]),
    .I1(\u_core/u_data/u_ram/mem[2] [0]),
    .I2(\u_core/u_data/u_ram/mem[1] [0]),
    .I3(\u_core/u_data/u_ram/mem[3] [0]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0357_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0565_  (.A1(\u_core/u_data/u_ram/_0356_ ),
    .A2(\u_core/u_data/u_ram/net123 ),
    .B1(\u_core/u_data/u_ram/_0357_ ),
    .B2(\u_core/u_data/u_ram/net125 ),
    .ZN(\u_core/u_data/u_ram/_0358_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0566_  (.I0(\u_core/u_data/u_ram/mem[4] [0]),
    .I1(\u_core/u_data/u_ram/mem[6] [0]),
    .I2(\u_core/u_data/u_ram/mem[5] [0]),
    .I3(\u_core/u_data/u_ram/mem[7] [0]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0359_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0567_  (.I0(\u_core/u_data/u_ram/mem[20] [0]),
    .I1(\u_core/u_data/u_ram/mem[22] [0]),
    .I2(\u_core/u_data/u_ram/mem[21] [0]),
    .I3(\u_core/u_data/u_ram/mem[23] [0]),
    .S0(\u_core/u_data/u_ram/net146 ),
    .S1(\u_core/u_data/u_ram/net138 ),
    .Z(\u_core/u_data/u_ram/_0360_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0568_  (.A1(\u_core/u_data/u_ram/net107 ),
    .A2(\u_core/u_data/u_ram/_0359_ ),
    .B1(\u_core/u_data/u_ram/_0360_ ),
    .B2(\u_core/u_data/u_ram/net114 ),
    .ZN(\u_core/u_data/u_ram/_0361_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0569_  (.I0(\u_core/u_data/u_ram/mem[8] [0]),
    .I1(\u_core/u_data/u_ram/mem[10] [0]),
    .I2(\u_core/u_data/u_ram/mem[9] [0]),
    .I3(\u_core/u_data/u_ram/mem[11] [0]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0362_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0570_  (.I0(\u_core/u_data/u_ram/mem[12] [0]),
    .I1(\u_core/u_data/u_ram/mem[14] [0]),
    .I2(\u_core/u_data/u_ram/mem[13] [0]),
    .I3(\u_core/u_data/u_ram/mem[15] [0]),
    .S0(\u_core/net144 ),
    .S1(\u_core/net137 ),
    .Z(\u_core/u_data/u_ram/_0363_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0571_  (.A1(\u_core/u_data/u_ram/net106 ),
    .A2(\u_core/u_data/u_ram/_0362_ ),
    .B1(\u_core/u_data/u_ram/_0363_ ),
    .B2(\u_core/u_data/u_ram/net105 ),
    .ZN(\u_core/u_data/u_ram/_0364_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0572_  (.I0(\u_core/u_data/u_ram/mem[24] [0]),
    .I1(\u_core/u_data/u_ram/mem[26] [0]),
    .I2(\u_core/u_data/u_ram/mem[25] [0]),
    .I3(\u_core/u_data/u_ram/mem[27] [0]),
    .S0(\u_core/u_data/u_ram/net147 ),
    .S1(\u_core/u_data/u_ram/net139 ),
    .Z(\u_core/u_data/u_ram/_0365_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0573_  (.I0(\u_core/u_data/u_ram/mem[16] [0]),
    .I1(\u_core/u_data/u_ram/mem[18] [0]),
    .I2(\u_core/u_data/u_ram/mem[17] [0]),
    .I3(\u_core/u_data/u_ram/mem[19] [0]),
    .S0(net188),
    .S1(\u_core/u_data/u_ram/net142 ),
    .Z(\u_core/u_data/u_ram/_0366_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0574_  (.A1(\u_core/u_data/u_ram/net111 ),
    .A2(\u_core/u_data/u_ram/_0365_ ),
    .B1(\u_core/u_data/u_ram/_0366_ ),
    .B2(\u_core/u_data/u_ram/net108 ),
    .ZN(\u_core/u_data/u_ram/_0367_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/u_ram/_0575_  (.A1(\u_core/u_data/u_ram/_0361_ ),
    .A2(\u_core/u_data/u_ram/_0358_ ),
    .A3(\u_core/u_data/u_ram/_0364_ ),
    .A4(\u_core/u_data/u_ram/_0367_ ),
    .ZN(\u_core/u_data/ram_rdata [0]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0576_  (.I0(\u_core/u_data/u_ram/mem[28] [7]),
    .I1(\u_core/u_data/u_ram/mem[30] [7]),
    .I2(\u_core/u_data/u_ram/mem[29] [7]),
    .I3(\u_core/u_data/u_ram/mem[31] [7]),
    .S0(\u_core/u_data/u_ram/net149 ),
    .S1(\u_core/u_data/u_ram/net141 ),
    .Z(\u_core/u_data/u_ram/_0368_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0577_  (.I0(\u_core/u_data/u_ram/mem[0] [7]),
    .I1(\u_core/u_data/u_ram/mem[2] [7]),
    .I2(\u_core/u_data/u_ram/mem[1] [7]),
    .I3(\u_core/u_data/u_ram/mem[3] [7]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0369_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0578_  (.A1(\u_core/u_data/u_ram/net123 ),
    .A2(\u_core/u_data/u_ram/_0368_ ),
    .B1(\u_core/u_data/u_ram/_0369_ ),
    .B2(\u_core/u_data/u_ram/net126 ),
    .ZN(\u_core/u_data/u_ram/_0370_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0579_  (.I0(\u_core/u_data/u_ram/mem[8] [7]),
    .I1(\u_core/u_data/u_ram/mem[10] [7]),
    .I2(\u_core/u_data/u_ram/mem[9] [7]),
    .I3(\u_core/u_data/u_ram/mem[11] [7]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0371_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0580_  (.I0(\u_core/u_data/u_ram/mem[20] [7]),
    .I1(\u_core/u_data/u_ram/mem[22] [7]),
    .I2(\u_core/u_data/u_ram/mem[21] [7]),
    .I3(\u_core/u_data/u_ram/mem[23] [7]),
    .S0(\u_core/u_data/u_ram/net146 ),
    .S1(\u_core/u_data/u_ram/net138 ),
    .Z(\u_core/u_data/u_ram/_0372_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0581_  (.A1(\u_core/u_data/u_ram/net106 ),
    .A2(\u_core/u_data/u_ram/_0371_ ),
    .B1(\u_core/u_data/u_ram/_0372_ ),
    .B2(\u_core/u_data/u_ram/net114 ),
    .ZN(\u_core/u_data/u_ram/_0373_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0582_  (.I0(\u_core/u_data/u_ram/mem[16] [7]),
    .I1(\u_core/u_data/u_ram/mem[18] [7]),
    .I2(\u_core/u_data/u_ram/mem[17] [7]),
    .I3(\u_core/u_data/u_ram/mem[19] [7]),
    .S0(\u_core/u_data/u_ram/net149 ),
    .S1(\u_core/u_data/u_ram/net141 ),
    .Z(\u_core/u_data/u_ram/_0374_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0583_  (.I0(\u_core/u_data/u_ram/mem[12] [7]),
    .I1(\u_core/u_data/u_ram/mem[14] [7]),
    .I2(\u_core/u_data/u_ram/mem[13] [7]),
    .I3(\u_core/u_data/u_ram/mem[15] [7]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0375_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0584_  (.A1(\u_core/u_data/u_ram/net108 ),
    .A2(\u_core/u_data/u_ram/_0374_ ),
    .B1(\u_core/u_data/u_ram/_0375_ ),
    .B2(\u_core/u_data/u_ram/net105 ),
    .ZN(\u_core/u_data/u_ram/_0376_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0585_  (.I0(\u_core/u_data/u_ram/mem[4] [7]),
    .I1(\u_core/u_data/u_ram/mem[6] [7]),
    .I2(\u_core/u_data/u_ram/mem[5] [7]),
    .I3(\u_core/u_data/u_ram/mem[7] [7]),
    .S0(\u_core/u_data/u_ram/net145 ),
    .S1(\u_core/u_data/u_ram/net136 ),
    .Z(\u_core/u_data/u_ram/_0377_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_data/u_ram/_0586_  (.I0(\u_core/u_data/u_ram/mem[24] [7]),
    .I1(\u_core/u_data/u_ram/mem[26] [7]),
    .I2(\u_core/u_data/u_ram/mem[25] [7]),
    .I3(\u_core/u_data/u_ram/mem[27] [7]),
    .S0(\u_core/u_data/u_ram/net147 ),
    .S1(\u_core/u_data/u_ram/net139 ),
    .Z(\u_core/u_data/u_ram/_0378_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_data/u_ram/_0587_  (.A1(\u_core/u_data/u_ram/net107 ),
    .A2(\u_core/u_data/u_ram/_0377_ ),
    .B1(\u_core/u_data/u_ram/_0378_ ),
    .B2(\u_core/u_data/u_ram/net111 ),
    .ZN(\u_core/u_data/u_ram/_0379_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_data/u_ram/_0588_  (.A1(\u_core/u_data/u_ram/_0370_ ),
    .A2(\u_core/u_data/u_ram/_0373_ ),
    .A3(\u_core/u_data/u_ram/_0376_ ),
    .A4(\u_core/u_data/u_ram/_0379_ ),
    .ZN(\u_core/u_data/ram_rdata [7]));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_ram/_0590_  (.I(\u_core/net137 ),
    .ZN(\u_core/u_data/u_ram/_0381_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_data/u_ram/_0591_  (.I(\u_core/net144 ),
    .ZN(\u_core/u_data/u_ram/_0382_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_data/u_ram/_0592_  (.A1(\u_core/u_data/u_ram/_0381_ ),
    .A2(\u_core/u_data/u_ram/_0382_ ),
    .A3(\u_core/u_data/_011_ ),
    .Z(\u_core/u_data/u_ram/_0383_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0594_  (.A1(\u_core/u_data/u_ram/net109 ),
    .A2(\u_core/u_data/u_ram/_0383_ ),
    .ZN(\u_core/u_data/u_ram/_0385_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0595_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[16] [2]),
    .S(\u_core/u_data/u_ram/_0385_ ),
    .Z(\u_core/u_data/u_ram/_0000_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0597_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[16] [1]),
    .S(\u_core/u_data/u_ram/_0385_ ),
    .Z(\u_core/u_data/u_ram/_0001_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0599_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[16] [0]),
    .S(\u_core/u_data/u_ram/_0385_ ),
    .Z(\u_core/u_data/u_ram/_0002_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_ram/_0602_  (.A1(\u_core/u_data/u_ram/_0381_ ),
    .A2(\u_core/net144 ),
    .ZN(\u_core/u_data/u_ram/_0390_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0603_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0390_ ),
    .A3(\u_core/u_data/u_ram/net109 ),
    .ZN(\u_core/u_data/u_ram/_0391_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0604_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[17] [6]),
    .S(\u_core/u_data/u_ram/_0391_ ),
    .Z(\u_core/u_data/u_ram/_0003_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0606_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[17] [5]),
    .S(\u_core/u_data/u_ram/_0391_ ),
    .Z(\u_core/u_data/u_ram/_0004_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0608_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[17] [4]),
    .S(\u_core/u_data/u_ram/_0391_ ),
    .Z(\u_core/u_data/u_ram/_0005_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0610_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[17] [3]),
    .S(\u_core/u_data/u_ram/_0391_ ),
    .Z(\u_core/u_data/u_ram/_0006_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0611_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[17] [2]),
    .S(\u_core/u_data/u_ram/_0391_ ),
    .Z(\u_core/u_data/u_ram/_0007_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0612_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[17] [1]),
    .S(\u_core/u_data/u_ram/_0391_ ),
    .Z(\u_core/u_data/u_ram/_0008_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0613_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[17] [0]),
    .S(\u_core/u_data/u_ram/_0391_ ),
    .Z(\u_core/u_data/u_ram/_0009_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_ram/_0614_  (.A1(net194),
    .A2(\u_core/u_data/u_ram/_0382_ ),
    .ZN(\u_core/u_data/u_ram/_0395_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0615_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0395_ ),
    .A3(\u_core/u_data/u_ram/net109 ),
    .ZN(\u_core/u_data/u_ram/_0396_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0616_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[18] [6]),
    .S(\u_core/u_data/u_ram/_0396_ ),
    .Z(\u_core/u_data/u_ram/_0010_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0617_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[18] [5]),
    .S(\u_core/u_data/u_ram/_0396_ ),
    .Z(\u_core/u_data/u_ram/_0011_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0618_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[18] [4]),
    .S(\u_core/u_data/u_ram/_0396_ ),
    .Z(\u_core/u_data/u_ram/_0012_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0619_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[18] [3]),
    .S(\u_core/u_data/u_ram/_0396_ ),
    .Z(\u_core/u_data/u_ram/_0013_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0620_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[18] [2]),
    .S(\u_core/u_data/u_ram/_0396_ ),
    .Z(\u_core/u_data/u_ram/_0014_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0621_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[18] [1]),
    .S(\u_core/u_data/u_ram/_0396_ ),
    .Z(\u_core/u_data/u_ram/_0015_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0622_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[18] [0]),
    .S(\u_core/u_data/u_ram/_0396_ ),
    .Z(\u_core/u_data/u_ram/_0016_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_data/u_ram/_0624_  (.A1(\u_core/net137 ),
    .A2(\u_core/net144 ),
    .A3(\u_core/u_data/_011_ ),
    .Z(\u_core/u_data/u_ram/_0398_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_ram/_0626_  (.A1(\u_core/u_data/u_ram/net109 ),
    .A2(\u_core/u_data/u_ram/_0398_ ),
    .Z(\u_core/u_data/u_ram/_0400_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0628_  (.I0(\u_core/u_data/u_ram/mem[19] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0400_ ),
    .Z(\u_core/u_data/u_ram/_0017_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0630_  (.I0(\u_core/u_data/u_ram/mem[19] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0400_ ),
    .Z(\u_core/u_data/u_ram/_0018_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0632_  (.I0(\u_core/u_data/u_ram/mem[19] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0400_ ),
    .Z(\u_core/u_data/u_ram/_0019_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0634_  (.I0(\u_core/u_data/u_ram/mem[19] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0400_ ),
    .Z(\u_core/u_data/u_ram/_0020_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0636_  (.I0(\u_core/u_data/u_ram/mem[19] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0400_ ),
    .Z(\u_core/u_data/u_ram/_0021_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0638_  (.I0(\u_core/u_data/u_ram/mem[19] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0400_ ),
    .Z(\u_core/u_data/u_ram/_0022_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0640_  (.I0(\u_core/u_data/u_ram/mem[19] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0400_ ),
    .Z(\u_core/u_data/u_ram/_0023_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_ram/_0641_  (.A1(\u_core/u_data/u_ram/net113 ),
    .A2(\u_core/u_data/u_ram/_0383_ ),
    .Z(\u_core/u_data/u_ram/_0408_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0643_  (.I0(\u_core/u_data/u_ram/mem[20] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0408_ ),
    .Z(\u_core/u_data/u_ram/_0024_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0644_  (.I0(\u_core/u_data/u_ram/mem[20] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0408_ ),
    .Z(\u_core/u_data/u_ram/_0025_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0645_  (.I0(\u_core/u_data/u_ram/mem[20] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0408_ ),
    .Z(\u_core/u_data/u_ram/_0026_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0646_  (.I0(\u_core/u_data/u_ram/mem[20] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0408_ ),
    .Z(\u_core/u_data/u_ram/_0027_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0647_  (.I0(\u_core/u_data/u_ram/mem[20] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0408_ ),
    .Z(\u_core/u_data/u_ram/_0028_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0648_  (.I0(\u_core/u_data/u_ram/mem[20] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0408_ ),
    .Z(\u_core/u_data/u_ram/_0029_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0649_  (.I0(\u_core/u_data/u_ram/mem[20] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0408_ ),
    .Z(\u_core/u_data/u_ram/_0030_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0650_  (.A1(io_addr_4152),
    .A2(\u_core/u_data/u_ram/_0263_ ),
    .A3(net195),
    .ZN(\u_core/u_data/u_ram/_0410_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0651_  (.A1(net194),
    .A2(\u_core/u_data/u_ram/_0382_ ),
    .A3(\u_core/u_data/_011_ ),
    .ZN(\u_core/u_data/u_ram/_0411_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_ram/_0652_  (.A1(\u_core/u_data/u_ram/_0410_ ),
    .A2(\u_core/u_data/u_ram/_0411_ ),
    .ZN(\u_core/u_data/u_ram/_0412_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0653_  (.I0(\u_core/u_data/u_ram/mem[21] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0412_ ),
    .Z(\u_core/u_data/u_ram/_0031_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0654_  (.I0(\u_core/u_data/u_ram/mem[21] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0412_ ),
    .Z(\u_core/u_data/u_ram/_0032_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0655_  (.I0(\u_core/u_data/u_ram/mem[21] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0412_ ),
    .Z(\u_core/u_data/u_ram/_0033_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0656_  (.I0(\u_core/u_data/u_ram/mem[21] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0412_ ),
    .Z(\u_core/u_data/u_ram/_0034_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0657_  (.I0(\u_core/u_data/u_ram/mem[21] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0412_ ),
    .Z(\u_core/u_data/u_ram/_0035_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0658_  (.I0(\u_core/u_data/u_ram/mem[21] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0412_ ),
    .Z(\u_core/u_data/u_ram/_0036_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0659_  (.I0(\u_core/u_data/u_ram/mem[21] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0412_ ),
    .Z(\u_core/u_data/u_ram/_0037_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0660_  (.A1(\u_core/u_data/u_ram/_0381_ ),
    .A2(\u_core/net144 ),
    .A3(\u_core/u_data/_011_ ),
    .ZN(\u_core/u_data/u_ram/_0413_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_ram/_0661_  (.A1(\u_core/u_data/u_ram/_0410_ ),
    .A2(\u_core/u_data/u_ram/_0413_ ),
    .ZN(\u_core/u_data/u_ram/_0414_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0662_  (.I0(\u_core/u_data/u_ram/mem[22] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0414_ ),
    .Z(\u_core/u_data/u_ram/_0038_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0663_  (.I0(\u_core/u_data/u_ram/mem[22] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0414_ ),
    .Z(\u_core/u_data/u_ram/_0039_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0664_  (.I0(\u_core/u_data/u_ram/mem[22] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0414_ ),
    .Z(\u_core/u_data/u_ram/_0040_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0665_  (.I0(\u_core/u_data/u_ram/mem[22] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0414_ ),
    .Z(\u_core/u_data/u_ram/_0041_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0666_  (.I0(\u_core/u_data/u_ram/mem[22] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0414_ ),
    .Z(\u_core/u_data/u_ram/_0042_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0667_  (.I0(\u_core/u_data/u_ram/mem[22] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0414_ ),
    .Z(\u_core/u_data/u_ram/_0043_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0668_  (.I0(\u_core/u_data/u_ram/mem[22] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0414_ ),
    .Z(\u_core/u_data/u_ram/_0044_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0669_  (.A1(\u_core/u_data/u_ram/net113 ),
    .A2(\u_core/u_data/u_ram/_0398_ ),
    .ZN(\u_core/u_data/u_ram/_0415_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0670_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[23] [6]),
    .S(\u_core/u_data/u_ram/_0415_ ),
    .Z(\u_core/u_data/u_ram/_0045_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0671_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[23] [5]),
    .S(\u_core/u_data/u_ram/_0415_ ),
    .Z(\u_core/u_data/u_ram/_0046_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0672_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[23] [4]),
    .S(\u_core/u_data/u_ram/_0415_ ),
    .Z(\u_core/u_data/u_ram/_0047_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0673_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[23] [3]),
    .S(\u_core/u_data/u_ram/_0415_ ),
    .Z(\u_core/u_data/u_ram/_0048_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0674_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[23] [2]),
    .S(\u_core/u_data/u_ram/_0415_ ),
    .Z(\u_core/u_data/u_ram/_0049_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0675_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[23] [1]),
    .S(\u_core/u_data/u_ram/_0415_ ),
    .Z(\u_core/u_data/u_ram/_0050_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0676_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[23] [0]),
    .S(\u_core/u_data/u_ram/_0415_ ),
    .Z(\u_core/u_data/u_ram/_0051_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_ram/_0677_  (.A1(\u_core/u_data/u_ram/net112 ),
    .A2(\u_core/u_data/u_ram/_0383_ ),
    .Z(\u_core/u_data/u_ram/_0416_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0679_  (.I0(\u_core/u_data/u_ram/mem[24] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0416_ ),
    .Z(\u_core/u_data/u_ram/_0052_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0680_  (.I0(\u_core/u_data/u_ram/mem[24] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0416_ ),
    .Z(\u_core/u_data/u_ram/_0053_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0681_  (.I0(\u_core/u_data/u_ram/mem[24] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0416_ ),
    .Z(\u_core/u_data/u_ram/_0054_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0682_  (.I0(\u_core/u_data/u_ram/mem[24] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0416_ ),
    .Z(\u_core/u_data/u_ram/_0055_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0683_  (.I0(\u_core/u_data/u_ram/mem[24] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0416_ ),
    .Z(\u_core/u_data/u_ram/_0056_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0684_  (.I0(\u_core/u_data/u_ram/mem[24] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0416_ ),
    .Z(\u_core/u_data/u_ram/_0057_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0685_  (.I0(\u_core/u_data/u_ram/mem[24] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0416_ ),
    .Z(\u_core/u_data/u_ram/_0058_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0686_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0390_ ),
    .A3(\u_core/u_data/u_ram/net111 ),
    .ZN(\u_core/u_data/u_ram/_0418_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0687_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[25] [6]),
    .S(\u_core/u_data/u_ram/_0418_ ),
    .Z(\u_core/u_data/u_ram/_0059_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0688_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[25] [5]),
    .S(\u_core/u_data/u_ram/_0418_ ),
    .Z(\u_core/u_data/u_ram/_0060_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0689_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[25] [4]),
    .S(\u_core/u_data/u_ram/_0418_ ),
    .Z(\u_core/u_data/u_ram/_0061_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0690_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[25] [3]),
    .S(\u_core/u_data/u_ram/_0418_ ),
    .Z(\u_core/u_data/u_ram/_0062_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0691_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[25] [2]),
    .S(\u_core/u_data/u_ram/_0418_ ),
    .Z(\u_core/u_data/u_ram/_0063_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0692_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[25] [1]),
    .S(\u_core/u_data/u_ram/_0418_ ),
    .Z(\u_core/u_data/u_ram/_0064_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0693_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[25] [0]),
    .S(\u_core/u_data/u_ram/_0418_ ),
    .Z(\u_core/u_data/u_ram/_0065_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0694_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0395_ ),
    .A3(\u_core/u_data/u_ram/net111 ),
    .ZN(\u_core/u_data/u_ram/_0419_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0695_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[26] [6]),
    .S(\u_core/u_data/u_ram/_0419_ ),
    .Z(\u_core/u_data/u_ram/_0066_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0696_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[26] [5]),
    .S(\u_core/u_data/u_ram/_0419_ ),
    .Z(\u_core/u_data/u_ram/_0067_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0697_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[26] [4]),
    .S(\u_core/u_data/u_ram/_0419_ ),
    .Z(\u_core/u_data/u_ram/_0068_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0698_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[26] [3]),
    .S(\u_core/u_data/u_ram/_0419_ ),
    .Z(\u_core/u_data/u_ram/_0069_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0699_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[26] [2]),
    .S(\u_core/u_data/u_ram/_0419_ ),
    .Z(\u_core/u_data/u_ram/_0070_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0700_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[26] [1]),
    .S(\u_core/u_data/u_ram/_0419_ ),
    .Z(\u_core/u_data/u_ram/_0071_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0701_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[26] [0]),
    .S(\u_core/u_data/u_ram/_0419_ ),
    .Z(\u_core/u_data/u_ram/_0072_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_ram/_0702_  (.A1(\u_core/u_data/u_ram/net111 ),
    .A2(\u_core/u_data/u_ram/_0398_ ),
    .Z(\u_core/u_data/u_ram/_0420_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0704_  (.I0(\u_core/u_data/u_ram/mem[27] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0420_ ),
    .Z(\u_core/u_data/u_ram/_0073_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0705_  (.I0(\u_core/u_data/u_ram/mem[27] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0420_ ),
    .Z(\u_core/u_data/u_ram/_0074_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0706_  (.I0(\u_core/u_data/u_ram/mem[27] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0420_ ),
    .Z(\u_core/u_data/u_ram/_0075_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0707_  (.I0(\u_core/u_data/u_ram/mem[27] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0420_ ),
    .Z(\u_core/u_data/u_ram/_0076_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0708_  (.I0(\u_core/u_data/u_ram/mem[27] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0420_ ),
    .Z(\u_core/u_data/u_ram/_0077_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0709_  (.I0(\u_core/u_data/u_ram/mem[27] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0420_ ),
    .Z(\u_core/u_data/u_ram/_0078_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0710_  (.I0(\u_core/u_data/u_ram/mem[27] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0420_ ),
    .Z(\u_core/u_data/u_ram/_0079_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0711_  (.A1(\u_core/u_data/u_ram/net123 ),
    .A2(\u_core/u_data/u_ram/_0383_ ),
    .ZN(\u_core/u_data/u_ram/_0422_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0712_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[28] [6]),
    .S(\u_core/u_data/u_ram/_0422_ ),
    .Z(\u_core/u_data/u_ram/_0080_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0713_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[28] [5]),
    .S(\u_core/u_data/u_ram/_0422_ ),
    .Z(\u_core/u_data/u_ram/_0081_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0714_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[28] [4]),
    .S(\u_core/u_data/u_ram/_0422_ ),
    .Z(\u_core/u_data/u_ram/_0082_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0715_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[28] [3]),
    .S(\u_core/u_data/u_ram/_0422_ ),
    .Z(\u_core/u_data/u_ram/_0083_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0716_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[28] [2]),
    .S(\u_core/u_data/u_ram/_0422_ ),
    .Z(\u_core/u_data/u_ram/_0084_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0717_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[28] [1]),
    .S(\u_core/u_data/u_ram/_0422_ ),
    .Z(\u_core/u_data/u_ram/_0085_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0718_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[28] [0]),
    .S(\u_core/u_data/u_ram/_0422_ ),
    .Z(\u_core/u_data/u_ram/_0086_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0719_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0390_ ),
    .A3(\u_core/u_data/u_ram/net124 ),
    .ZN(\u_core/u_data/u_ram/_0423_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0720_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[29] [6]),
    .S(\u_core/u_data/u_ram/_0423_ ),
    .Z(\u_core/u_data/u_ram/_0087_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0721_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[29] [5]),
    .S(\u_core/u_data/u_ram/_0423_ ),
    .Z(\u_core/u_data/u_ram/_0088_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0722_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[29] [4]),
    .S(\u_core/u_data/u_ram/_0423_ ),
    .Z(\u_core/u_data/u_ram/_0089_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0723_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[29] [3]),
    .S(\u_core/u_data/u_ram/_0423_ ),
    .Z(\u_core/u_data/u_ram/_0090_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0724_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[29] [2]),
    .S(\u_core/u_data/u_ram/_0423_ ),
    .Z(\u_core/u_data/u_ram/_0091_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0725_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[29] [1]),
    .S(\u_core/u_data/u_ram/_0423_ ),
    .Z(\u_core/u_data/u_ram/_0092_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0726_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[29] [0]),
    .S(\u_core/u_data/u_ram/_0423_ ),
    .Z(\u_core/u_data/u_ram/_0093_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0727_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0395_ ),
    .A3(\u_core/u_data/u_ram/net123 ),
    .ZN(\u_core/u_data/u_ram/_0424_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0728_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[30] [6]),
    .S(\u_core/u_data/u_ram/_0424_ ),
    .Z(\u_core/u_data/u_ram/_0094_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0729_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[30] [5]),
    .S(\u_core/u_data/u_ram/_0424_ ),
    .Z(\u_core/u_data/u_ram/_0095_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0730_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[30] [4]),
    .S(\u_core/u_data/u_ram/_0424_ ),
    .Z(\u_core/u_data/u_ram/_0096_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0731_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[30] [3]),
    .S(\u_core/u_data/u_ram/_0424_ ),
    .Z(\u_core/u_data/u_ram/_0097_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0732_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[30] [2]),
    .S(\u_core/u_data/u_ram/_0424_ ),
    .Z(\u_core/u_data/u_ram/_0098_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0733_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[30] [1]),
    .S(\u_core/u_data/u_ram/_0424_ ),
    .Z(\u_core/u_data/u_ram/_0099_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0734_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[30] [0]),
    .S(\u_core/u_data/u_ram/_0424_ ),
    .Z(\u_core/u_data/u_ram/_0100_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0735_  (.A1(\u_core/u_data/u_ram/net123 ),
    .A2(\u_core/u_data/u_ram/_0398_ ),
    .ZN(\u_core/u_data/u_ram/_0425_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0736_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[31] [6]),
    .S(\u_core/u_data/u_ram/_0425_ ),
    .Z(\u_core/u_data/u_ram/_0101_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0737_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[31] [5]),
    .S(\u_core/u_data/u_ram/_0425_ ),
    .Z(\u_core/u_data/u_ram/_0102_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0738_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[31] [4]),
    .S(\u_core/u_data/u_ram/_0425_ ),
    .Z(\u_core/u_data/u_ram/_0103_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0739_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[31] [3]),
    .S(\u_core/u_data/u_ram/_0425_ ),
    .Z(\u_core/u_data/u_ram/_0104_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0740_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[31] [2]),
    .S(\u_core/u_data/u_ram/_0425_ ),
    .Z(\u_core/u_data/u_ram/_0105_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0741_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[31] [1]),
    .S(\u_core/u_data/u_ram/_0425_ ),
    .Z(\u_core/u_data/u_ram/_0106_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0742_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[31] [0]),
    .S(\u_core/u_data/u_ram/_0425_ ),
    .Z(\u_core/u_data/u_ram/_0107_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0743_  (.A1(\u_core/u_data/u_ram/net125 ),
    .A2(\u_core/u_data/u_ram/_0383_ ),
    .ZN(\u_core/u_data/u_ram/_0426_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0744_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[0] [6]),
    .S(\u_core/u_data/u_ram/_0426_ ),
    .Z(\u_core/u_data/u_ram/_0108_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0745_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[0] [5]),
    .S(\u_core/u_data/u_ram/_0426_ ),
    .Z(\u_core/u_data/u_ram/_0109_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0746_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[0] [4]),
    .S(\u_core/u_data/u_ram/_0426_ ),
    .Z(\u_core/u_data/u_ram/_0110_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0747_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[0] [3]),
    .S(\u_core/u_data/u_ram/_0426_ ),
    .Z(\u_core/u_data/u_ram/_0111_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0749_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[0] [2]),
    .S(\u_core/u_data/u_ram/_0426_ ),
    .Z(\u_core/u_data/u_ram/_0112_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0751_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[0] [1]),
    .S(\u_core/u_data/u_ram/_0426_ ),
    .Z(\u_core/u_data/u_ram/_0113_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0753_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[0] [0]),
    .S(\u_core/u_data/u_ram/_0426_ ),
    .Z(\u_core/u_data/u_ram/_0114_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0755_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/net125 ),
    .A3(\u_core/u_data/u_ram/_0390_ ),
    .ZN(\u_core/u_data/u_ram/_0431_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0756_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[1] [6]),
    .S(\u_core/u_data/u_ram/_0431_ ),
    .Z(\u_core/u_data/u_ram/_0115_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0758_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[1] [5]),
    .S(\u_core/u_data/u_ram/_0431_ ),
    .Z(\u_core/u_data/u_ram/_0116_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0760_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[1] [4]),
    .S(\u_core/u_data/u_ram/_0431_ ),
    .Z(\u_core/u_data/u_ram/_0117_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0762_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[1] [3]),
    .S(\u_core/u_data/u_ram/_0431_ ),
    .Z(\u_core/u_data/u_ram/_0118_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0763_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[1] [2]),
    .S(\u_core/u_data/u_ram/_0431_ ),
    .Z(\u_core/u_data/u_ram/_0119_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0764_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[1] [1]),
    .S(\u_core/u_data/u_ram/_0431_ ),
    .Z(\u_core/u_data/u_ram/_0120_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0765_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[1] [0]),
    .S(\u_core/u_data/u_ram/_0431_ ),
    .Z(\u_core/u_data/u_ram/_0121_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0766_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/net125 ),
    .A3(\u_core/u_data/u_ram/_0395_ ),
    .ZN(\u_core/u_data/u_ram/_0435_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0767_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[2] [6]),
    .S(\u_core/u_data/u_ram/_0435_ ),
    .Z(\u_core/u_data/u_ram/_0122_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0768_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[2] [5]),
    .S(\u_core/u_data/u_ram/_0435_ ),
    .Z(\u_core/u_data/u_ram/_0123_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0769_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[2] [4]),
    .S(\u_core/u_data/u_ram/_0435_ ),
    .Z(\u_core/u_data/u_ram/_0124_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0770_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[2] [3]),
    .S(\u_core/u_data/u_ram/_0435_ ),
    .Z(\u_core/u_data/u_ram/_0125_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0771_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[2] [2]),
    .S(\u_core/u_data/u_ram/_0435_ ),
    .Z(\u_core/u_data/u_ram/_0126_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0772_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[2] [1]),
    .S(\u_core/u_data/u_ram/_0435_ ),
    .Z(\u_core/u_data/u_ram/_0127_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0773_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[2] [0]),
    .S(\u_core/u_data/u_ram/_0435_ ),
    .Z(\u_core/u_data/u_ram/_0128_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0774_  (.A1(\u_core/u_data/u_ram/net125 ),
    .A2(\u_core/u_data/u_ram/_0398_ ),
    .ZN(\u_core/u_data/u_ram/_0436_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0775_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[3] [6]),
    .S(\u_core/u_data/u_ram/_0436_ ),
    .Z(\u_core/u_data/u_ram/_0129_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0776_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[3] [5]),
    .S(\u_core/u_data/u_ram/_0436_ ),
    .Z(\u_core/u_data/u_ram/_0130_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0777_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[3] [4]),
    .S(\u_core/u_data/u_ram/_0436_ ),
    .Z(\u_core/u_data/u_ram/_0131_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0778_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[3] [3]),
    .S(\u_core/u_data/u_ram/_0436_ ),
    .Z(\u_core/u_data/u_ram/_0132_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0779_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[3] [2]),
    .S(\u_core/u_data/u_ram/_0436_ ),
    .Z(\u_core/u_data/u_ram/_0133_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0780_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[3] [1]),
    .S(\u_core/u_data/u_ram/_0436_ ),
    .Z(\u_core/u_data/u_ram/_0134_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0781_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[3] [0]),
    .S(\u_core/u_data/u_ram/_0436_ ),
    .Z(\u_core/u_data/u_ram/_0135_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0782_  (.A1(\u_core/u_data/u_ram/net107 ),
    .A2(\u_core/u_data/u_ram/_0383_ ),
    .ZN(\u_core/u_data/u_ram/_0437_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0783_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[4] [6]),
    .S(\u_core/u_data/u_ram/_0437_ ),
    .Z(\u_core/u_data/u_ram/_0136_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0784_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[4] [5]),
    .S(\u_core/u_data/u_ram/_0437_ ),
    .Z(\u_core/u_data/u_ram/_0137_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0785_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[4] [4]),
    .S(\u_core/u_data/u_ram/_0437_ ),
    .Z(\u_core/u_data/u_ram/_0138_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0786_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[4] [3]),
    .S(\u_core/u_data/u_ram/_0437_ ),
    .Z(\u_core/u_data/u_ram/_0139_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0787_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[4] [2]),
    .S(\u_core/u_data/u_ram/_0437_ ),
    .Z(\u_core/u_data/u_ram/_0140_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0788_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[4] [1]),
    .S(\u_core/u_data/u_ram/_0437_ ),
    .Z(\u_core/u_data/u_ram/_0141_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0789_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[4] [0]),
    .S(\u_core/u_data/u_ram/_0437_ ),
    .Z(\u_core/u_data/u_ram/_0142_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_data/u_ram/_0790_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0390_ ),
    .A3(\u_core/u_data/u_ram/net107 ),
    .Z(\u_core/u_data/u_ram/_0438_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0792_  (.I0(\u_core/u_data/u_ram/mem[5] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0438_ ),
    .Z(\u_core/u_data/u_ram/_0143_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0793_  (.I0(\u_core/u_data/u_ram/mem[5] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0438_ ),
    .Z(\u_core/u_data/u_ram/_0144_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0794_  (.I0(\u_core/u_data/u_ram/mem[5] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0438_ ),
    .Z(\u_core/u_data/u_ram/_0145_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0795_  (.I0(\u_core/u_data/u_ram/mem[5] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0438_ ),
    .Z(\u_core/u_data/u_ram/_0146_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0796_  (.I0(\u_core/u_data/u_ram/mem[5] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0438_ ),
    .Z(\u_core/u_data/u_ram/_0147_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0797_  (.I0(\u_core/u_data/u_ram/mem[5] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0438_ ),
    .Z(\u_core/u_data/u_ram/_0148_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0798_  (.I0(\u_core/u_data/u_ram/mem[5] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0438_ ),
    .Z(\u_core/u_data/u_ram/_0149_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_data/u_ram/_0799_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0395_ ),
    .A3(\u_core/u_data/u_ram/net107 ),
    .Z(\u_core/u_data/u_ram/_0440_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0801_  (.I0(\u_core/u_data/u_ram/mem[6] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0440_ ),
    .Z(\u_core/u_data/u_ram/_0150_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0802_  (.I0(\u_core/u_data/u_ram/mem[6] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0440_ ),
    .Z(\u_core/u_data/u_ram/_0151_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0803_  (.I0(\u_core/u_data/u_ram/mem[6] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0440_ ),
    .Z(\u_core/u_data/u_ram/_0152_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0804_  (.I0(\u_core/u_data/u_ram/mem[6] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0440_ ),
    .Z(\u_core/u_data/u_ram/_0153_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0805_  (.I0(\u_core/u_data/u_ram/mem[6] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0440_ ),
    .Z(\u_core/u_data/u_ram/_0154_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0806_  (.I0(\u_core/u_data/u_ram/mem[6] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0440_ ),
    .Z(\u_core/u_data/u_ram/_0155_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0807_  (.I0(\u_core/u_data/u_ram/mem[6] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0440_ ),
    .Z(\u_core/u_data/u_ram/_0156_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0808_  (.A1(\u_core/u_data/u_ram/net107 ),
    .A2(\u_core/u_data/u_ram/_0398_ ),
    .ZN(\u_core/u_data/u_ram/_0442_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0809_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[7] [6]),
    .S(\u_core/u_data/u_ram/_0442_ ),
    .Z(\u_core/u_data/u_ram/_0157_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0810_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[7] [5]),
    .S(\u_core/u_data/u_ram/_0442_ ),
    .Z(\u_core/u_data/u_ram/_0158_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0811_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[7] [4]),
    .S(\u_core/u_data/u_ram/_0442_ ),
    .Z(\u_core/u_data/u_ram/_0159_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0812_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[7] [3]),
    .S(\u_core/u_data/u_ram/_0442_ ),
    .Z(\u_core/u_data/u_ram/_0160_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0813_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[7] [2]),
    .S(\u_core/u_data/u_ram/_0442_ ),
    .Z(\u_core/u_data/u_ram/_0161_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0814_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[7] [1]),
    .S(\u_core/u_data/u_ram/_0442_ ),
    .Z(\u_core/u_data/u_ram/_0162_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0815_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[7] [0]),
    .S(\u_core/u_data/u_ram/_0442_ ),
    .Z(\u_core/u_data/u_ram/_0163_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0816_  (.A1(\u_core/u_data/u_ram/net106 ),
    .A2(\u_core/u_data/u_ram/_0383_ ),
    .ZN(\u_core/u_data/u_ram/_0443_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0817_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[8] [6]),
    .S(\u_core/u_data/u_ram/_0443_ ),
    .Z(\u_core/u_data/u_ram/_0164_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0818_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[8] [5]),
    .S(\u_core/u_data/u_ram/_0443_ ),
    .Z(\u_core/u_data/u_ram/_0165_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0819_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[8] [4]),
    .S(\u_core/u_data/u_ram/_0443_ ),
    .Z(\u_core/u_data/u_ram/_0166_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0820_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[8] [3]),
    .S(\u_core/u_data/u_ram/_0443_ ),
    .Z(\u_core/u_data/u_ram/_0167_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0821_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[8] [2]),
    .S(\u_core/u_data/u_ram/_0443_ ),
    .Z(\u_core/u_data/u_ram/_0168_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0822_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[8] [1]),
    .S(\u_core/u_data/u_ram/_0443_ ),
    .Z(\u_core/u_data/u_ram/_0169_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0823_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[8] [0]),
    .S(\u_core/u_data/u_ram/_0443_ ),
    .Z(\u_core/u_data/u_ram/_0170_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0824_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0390_ ),
    .A3(\u_core/u_data/u_ram/net106 ),
    .ZN(\u_core/u_data/u_ram/_0444_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0825_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[9] [6]),
    .S(\u_core/u_data/u_ram/_0444_ ),
    .Z(\u_core/u_data/u_ram/_0171_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0826_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[9] [5]),
    .S(\u_core/u_data/u_ram/_0444_ ),
    .Z(\u_core/u_data/u_ram/_0172_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0827_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[9] [4]),
    .S(\u_core/u_data/u_ram/_0444_ ),
    .Z(\u_core/u_data/u_ram/_0173_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0828_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[9] [3]),
    .S(\u_core/u_data/u_ram/_0444_ ),
    .Z(\u_core/u_data/u_ram/_0174_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0829_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[9] [2]),
    .S(\u_core/u_data/u_ram/_0444_ ),
    .Z(\u_core/u_data/u_ram/_0175_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0830_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[9] [1]),
    .S(\u_core/u_data/u_ram/_0444_ ),
    .Z(\u_core/u_data/u_ram/_0176_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0831_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[9] [0]),
    .S(\u_core/u_data/u_ram/_0444_ ),
    .Z(\u_core/u_data/u_ram/_0177_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0832_  (.A1(\u_core/u_data/_011_ ),
    .A2(\u_core/u_data/u_ram/_0395_ ),
    .A3(\u_core/u_data/u_ram/net106 ),
    .ZN(\u_core/u_data/u_ram/_0445_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0833_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[10] [6]),
    .S(\u_core/u_data/u_ram/_0445_ ),
    .Z(\u_core/u_data/u_ram/_0178_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0834_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[10] [5]),
    .S(\u_core/u_data/u_ram/_0445_ ),
    .Z(\u_core/u_data/u_ram/_0179_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0835_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[10] [4]),
    .S(\u_core/u_data/u_ram/_0445_ ),
    .Z(\u_core/u_data/u_ram/_0180_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0836_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[10] [3]),
    .S(\u_core/u_data/u_ram/_0445_ ),
    .Z(\u_core/u_data/u_ram/_0181_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0837_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[10] [2]),
    .S(\u_core/u_data/u_ram/_0445_ ),
    .Z(\u_core/u_data/u_ram/_0182_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0838_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[10] [1]),
    .S(\u_core/u_data/u_ram/_0445_ ),
    .Z(\u_core/u_data/u_ram/_0183_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0839_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[10] [0]),
    .S(\u_core/u_data/u_ram/_0445_ ),
    .Z(\u_core/u_data/u_ram/_0184_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_ram/_0840_  (.A1(\u_core/u_data/u_ram/net106 ),
    .A2(\u_core/u_data/u_ram/_0398_ ),
    .Z(\u_core/u_data/u_ram/_0446_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0842_  (.I0(\u_core/u_data/u_ram/mem[11] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0446_ ),
    .Z(\u_core/u_data/u_ram/_0185_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0843_  (.I0(\u_core/u_data/u_ram/mem[11] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0446_ ),
    .Z(\u_core/u_data/u_ram/_0186_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0844_  (.I0(\u_core/u_data/u_ram/mem[11] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0446_ ),
    .Z(\u_core/u_data/u_ram/_0187_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0845_  (.I0(\u_core/u_data/u_ram/mem[11] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0446_ ),
    .Z(\u_core/u_data/u_ram/_0188_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0846_  (.I0(\u_core/u_data/u_ram/mem[11] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0446_ ),
    .Z(\u_core/u_data/u_ram/_0189_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0847_  (.I0(\u_core/u_data/u_ram/mem[11] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0446_ ),
    .Z(\u_core/u_data/u_ram/_0190_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0848_  (.I0(\u_core/u_data/u_ram/mem[11] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0446_ ),
    .Z(\u_core/u_data/u_ram/_0191_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_data/u_ram/_0849_  (.A1(\u_core/u_data/u_ram/net105 ),
    .A2(\u_core/u_data/u_ram/_0383_ ),
    .Z(\u_core/u_data/u_ram/_0448_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0851_  (.I0(\u_core/u_data/u_ram/mem[12] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0448_ ),
    .Z(\u_core/u_data/u_ram/_0192_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0852_  (.I0(\u_core/u_data/u_ram/mem[12] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0448_ ),
    .Z(\u_core/u_data/u_ram/_0193_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0853_  (.I0(\u_core/u_data/u_ram/mem[12] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0448_ ),
    .Z(\u_core/u_data/u_ram/_0194_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0854_  (.I0(\u_core/u_data/u_ram/mem[12] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0448_ ),
    .Z(\u_core/u_data/u_ram/_0195_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0855_  (.I0(\u_core/u_data/u_ram/mem[12] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0448_ ),
    .Z(\u_core/u_data/u_ram/_0196_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0856_  (.I0(\u_core/u_data/u_ram/mem[12] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0448_ ),
    .Z(\u_core/u_data/u_ram/_0197_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0857_  (.I0(\u_core/u_data/u_ram/mem[12] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0448_ ),
    .Z(\u_core/u_data/u_ram/_0198_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_data/u_ram/_0858_  (.A1(\u_core/u_data/u_ram/_0270_ ),
    .A2(io_addr_3),
    .A3(net195),
    .ZN(\u_core/u_data/u_ram/_0450_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_ram/_0859_  (.A1(\u_core/u_data/u_ram/_0450_ ),
    .A2(\u_core/u_data/u_ram/_0411_ ),
    .ZN(\u_core/u_data/u_ram/_0451_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0860_  (.I0(\u_core/u_data/u_ram/mem[13] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0451_ ),
    .Z(\u_core/u_data/u_ram/_0199_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0861_  (.I0(\u_core/u_data/u_ram/mem[13] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0451_ ),
    .Z(\u_core/u_data/u_ram/_0200_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0862_  (.I0(\u_core/u_data/u_ram/mem[13] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0451_ ),
    .Z(\u_core/u_data/u_ram/_0201_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0863_  (.I0(\u_core/u_data/u_ram/mem[13] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0451_ ),
    .Z(\u_core/u_data/u_ram/_0202_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0864_  (.I0(\u_core/u_data/u_ram/mem[13] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0451_ ),
    .Z(\u_core/u_data/u_ram/_0203_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0865_  (.I0(\u_core/u_data/u_ram/mem[13] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0451_ ),
    .Z(\u_core/u_data/u_ram/_0204_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0866_  (.I0(\u_core/u_data/u_ram/mem[13] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0451_ ),
    .Z(\u_core/u_data/u_ram/_0205_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_data/u_ram/_0867_  (.A1(\u_core/u_data/u_ram/_0450_ ),
    .A2(\u_core/u_data/u_ram/_0413_ ),
    .ZN(\u_core/u_data/u_ram/_0452_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0868_  (.I0(\u_core/u_data/u_ram/mem[14] [6]),
    .I1(\u_core/net122 ),
    .S(\u_core/u_data/u_ram/_0452_ ),
    .Z(\u_core/u_data/u_ram/_0206_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0869_  (.I0(\u_core/u_data/u_ram/mem[14] [5]),
    .I1(\u_core/net135 ),
    .S(\u_core/u_data/u_ram/_0452_ ),
    .Z(\u_core/u_data/u_ram/_0207_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0870_  (.I0(\u_core/u_data/u_ram/mem[14] [4]),
    .I1(\u_core/net121 ),
    .S(\u_core/u_data/u_ram/_0452_ ),
    .Z(\u_core/u_data/u_ram/_0208_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0871_  (.I0(\u_core/u_data/u_ram/mem[14] [3]),
    .I1(\u_core/net120 ),
    .S(\u_core/u_data/u_ram/_0452_ ),
    .Z(\u_core/u_data/u_ram/_0209_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0872_  (.I0(\u_core/u_data/u_ram/mem[14] [2]),
    .I1(\u_core/net119 ),
    .S(\u_core/u_data/u_ram/_0452_ ),
    .Z(\u_core/u_data/u_ram/_0210_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0873_  (.I0(\u_core/u_data/u_ram/mem[14] [1]),
    .I1(\u_core/net134 ),
    .S(\u_core/u_data/u_ram/_0452_ ),
    .Z(\u_core/u_data/u_ram/_0211_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0874_  (.I0(\u_core/u_data/u_ram/mem[14] [0]),
    .I1(\u_core/net155 ),
    .S(\u_core/u_data/u_ram/_0452_ ),
    .Z(\u_core/u_data/u_ram/_0212_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_data/u_ram/_0875_  (.A1(\u_core/u_data/u_ram/net105 ),
    .A2(\u_core/u_data/u_ram/_0398_ ),
    .ZN(\u_core/u_data/u_ram/_0453_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0876_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[15] [6]),
    .S(\u_core/u_data/u_ram/_0453_ ),
    .Z(\u_core/u_data/u_ram/_0213_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0877_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[15] [5]),
    .S(\u_core/u_data/u_ram/_0453_ ),
    .Z(\u_core/u_data/u_ram/_0214_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0878_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[15] [4]),
    .S(\u_core/u_data/u_ram/_0453_ ),
    .Z(\u_core/u_data/u_ram/_0215_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0879_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[15] [3]),
    .S(\u_core/u_data/u_ram/_0453_ ),
    .Z(\u_core/u_data/u_ram/_0216_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0880_  (.I0(\u_core/net119 ),
    .I1(\u_core/u_data/u_ram/mem[15] [2]),
    .S(\u_core/u_data/u_ram/_0453_ ),
    .Z(\u_core/u_data/u_ram/_0217_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0881_  (.I0(\u_core/net134 ),
    .I1(\u_core/u_data/u_ram/mem[15] [1]),
    .S(\u_core/u_data/u_ram/_0453_ ),
    .Z(\u_core/u_data/u_ram/_0218_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0882_  (.I0(\u_core/net155 ),
    .I1(\u_core/u_data/u_ram/mem[15] [0]),
    .S(\u_core/u_data/u_ram/_0453_ ),
    .Z(\u_core/u_data/u_ram/_0219_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0883_  (.I0(\u_core/net122 ),
    .I1(\u_core/u_data/u_ram/mem[16] [6]),
    .S(\u_core/u_data/u_ram/_0385_ ),
    .Z(\u_core/u_data/u_ram/_0220_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0884_  (.I0(\u_core/net135 ),
    .I1(\u_core/u_data/u_ram/mem[16] [5]),
    .S(\u_core/u_data/u_ram/_0385_ ),
    .Z(\u_core/u_data/u_ram/_0221_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0885_  (.I0(\u_core/net121 ),
    .I1(\u_core/u_data/u_ram/mem[16] [4]),
    .S(\u_core/u_data/u_ram/_0385_ ),
    .Z(\u_core/u_data/u_ram/_0222_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0887_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[31] [7]),
    .S(\u_core/u_data/u_ram/_0425_ ),
    .Z(\u_core/u_data/u_ram/_0223_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0888_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[30] [7]),
    .S(\u_core/u_data/u_ram/_0424_ ),
    .Z(\u_core/u_data/u_ram/_0224_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0889_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[29] [7]),
    .S(\u_core/u_data/u_ram/_0423_ ),
    .Z(\u_core/u_data/u_ram/_0225_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0890_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[28] [7]),
    .S(\u_core/u_data/u_ram/_0422_ ),
    .Z(\u_core/u_data/u_ram/_0226_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0892_  (.I0(\u_core/u_data/u_ram/mem[27] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0420_ ),
    .Z(\u_core/u_data/u_ram/_0227_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0893_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[26] [7]),
    .S(\u_core/u_data/u_ram/_0419_ ),
    .Z(\u_core/u_data/u_ram/_0228_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0894_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[25] [7]),
    .S(\u_core/u_data/u_ram/_0418_ ),
    .Z(\u_core/u_data/u_ram/_0229_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0895_  (.I0(\u_core/u_data/u_ram/mem[24] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0416_ ),
    .Z(\u_core/u_data/u_ram/_0230_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0896_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[23] [7]),
    .S(\u_core/u_data/u_ram/_0415_ ),
    .Z(\u_core/u_data/u_ram/_0231_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0897_  (.I0(\u_core/u_data/u_ram/mem[22] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0414_ ),
    .Z(\u_core/u_data/u_ram/_0232_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0898_  (.I0(\u_core/u_data/u_ram/mem[21] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0412_ ),
    .Z(\u_core/u_data/u_ram/_0233_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0899_  (.I0(\u_core/u_data/u_ram/mem[20] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0408_ ),
    .Z(\u_core/u_data/u_ram/_0234_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0900_  (.I0(\u_core/u_data/u_ram/mem[19] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0400_ ),
    .Z(\u_core/u_data/u_ram/_0235_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0901_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[18] [7]),
    .S(\u_core/u_data/u_ram/_0396_ ),
    .Z(\u_core/u_data/u_ram/_0236_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0902_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[17] [7]),
    .S(\u_core/u_data/u_ram/_0391_ ),
    .Z(\u_core/u_data/u_ram/_0237_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0903_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[16] [7]),
    .S(\u_core/u_data/u_ram/_0385_ ),
    .Z(\u_core/u_data/u_ram/_0238_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0905_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[15] [7]),
    .S(\u_core/u_data/u_ram/_0453_ ),
    .Z(\u_core/u_data/u_ram/_0239_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0906_  (.I0(\u_core/u_data/u_ram/mem[14] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0452_ ),
    .Z(\u_core/u_data/u_ram/_0240_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0907_  (.I0(\u_core/u_data/u_ram/mem[13] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0451_ ),
    .Z(\u_core/u_data/u_ram/_0241_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0908_  (.I0(\u_core/u_data/u_ram/mem[12] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0448_ ),
    .Z(\u_core/u_data/u_ram/_0242_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0909_  (.I0(\u_core/u_data/u_ram/mem[11] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0446_ ),
    .Z(\u_core/u_data/u_ram/_0243_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0910_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[10] [7]),
    .S(\u_core/u_data/u_ram/_0445_ ),
    .Z(\u_core/u_data/u_ram/_0244_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0911_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[9] [7]),
    .S(\u_core/u_data/u_ram/_0444_ ),
    .Z(\u_core/u_data/u_ram/_0245_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0912_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[8] [7]),
    .S(\u_core/u_data/u_ram/_0443_ ),
    .Z(\u_core/u_data/u_ram/_0246_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0913_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[7] [7]),
    .S(\u_core/u_data/u_ram/_0442_ ),
    .Z(\u_core/u_data/u_ram/_0247_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0914_  (.I0(\u_core/u_data/u_ram/mem[6] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0440_ ),
    .Z(\u_core/u_data/u_ram/_0248_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0915_  (.I0(\u_core/u_data/u_ram/mem[5] [7]),
    .I1(\u_core/net129 ),
    .S(\u_core/u_data/u_ram/_0438_ ),
    .Z(\u_core/u_data/u_ram/_0249_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0916_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[4] [7]),
    .S(\u_core/u_data/u_ram/_0437_ ),
    .Z(\u_core/u_data/u_ram/_0250_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0917_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[3] [7]),
    .S(\u_core/u_data/u_ram/_0436_ ),
    .Z(\u_core/u_data/u_ram/_0251_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0918_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[2] [7]),
    .S(\u_core/u_data/u_ram/_0435_ ),
    .Z(\u_core/u_data/u_ram/_0252_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0919_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[1] [7]),
    .S(\u_core/u_data/u_ram/_0431_ ),
    .Z(\u_core/u_data/u_ram/_0253_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0920_  (.I0(\u_core/net129 ),
    .I1(\u_core/u_data/u_ram/mem[0] [7]),
    .S(\u_core/u_data/u_ram/_0426_ ),
    .Z(\u_core/u_data/u_ram/_0254_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_data/u_ram/_0921_  (.I0(\u_core/net120 ),
    .I1(\u_core/u_data/u_ram/mem[16] [3]),
    .S(\u_core/u_data/u_ram/_0385_ ),
    .Z(\u_core/u_data/u_ram/_0255_ ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0922_  (.D(\u_core/u_data/u_ram/_0107_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[31] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0923_  (.D(\u_core/u_data/u_ram/_0106_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[31] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0924_  (.D(\u_core/u_data/u_ram/_0105_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[31] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0925_  (.D(\u_core/u_data/u_ram/_0104_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[31] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0926_  (.D(\u_core/u_data/u_ram/_0103_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[31] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0927_  (.D(\u_core/u_data/u_ram/_0102_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[31] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0928_  (.D(\u_core/u_data/u_ram/_0101_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[31] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0929_  (.D(\u_core/u_data/u_ram/_0223_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[31] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0930_  (.D(\u_core/u_data/u_ram/_0100_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[30] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0931_  (.D(\u_core/u_data/u_ram/_0099_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[30] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0932_  (.D(\u_core/u_data/u_ram/_0098_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[30] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0933_  (.D(\u_core/u_data/u_ram/_0097_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[30] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0934_  (.D(\u_core/u_data/u_ram/_0096_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[30] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0935_  (.D(\u_core/u_data/u_ram/_0095_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[30] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0936_  (.D(\u_core/u_data/u_ram/_0094_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[30] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0937_  (.D(\u_core/u_data/u_ram/_0224_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[30] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0938_  (.D(\u_core/u_data/u_ram/_0093_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[29] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0939_  (.D(\u_core/u_data/u_ram/_0092_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[29] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0940_  (.D(\u_core/u_data/u_ram/_0091_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[29] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0941_  (.D(\u_core/u_data/u_ram/_0090_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[29] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0942_  (.D(\u_core/u_data/u_ram/_0089_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[29] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0943_  (.D(\u_core/u_data/u_ram/_0088_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[29] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0944_  (.D(\u_core/u_data/u_ram/_0087_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[29] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0945_  (.D(\u_core/u_data/u_ram/_0225_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[29] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0946_  (.D(\u_core/u_data/u_ram/_0086_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[28] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0947_  (.D(\u_core/u_data/u_ram/_0085_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[28] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0948_  (.D(\u_core/u_data/u_ram/_0084_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[28] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0949_  (.D(\u_core/u_data/u_ram/_0083_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[28] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0950_  (.D(\u_core/u_data/u_ram/_0082_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[28] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0951_  (.D(\u_core/u_data/u_ram/_0081_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[28] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0952_  (.D(\u_core/u_data/u_ram/_0080_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[28] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0953_  (.D(\u_core/u_data/u_ram/_0226_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[28] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0954_  (.D(\u_core/u_data/u_ram/_0079_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[27] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0955_  (.D(\u_core/u_data/u_ram/_0078_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[27] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0956_  (.D(\u_core/u_data/u_ram/_0077_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[27] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0957_  (.D(\u_core/u_data/u_ram/_0076_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[27] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0958_  (.D(\u_core/u_data/u_ram/_0075_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[27] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0959_  (.D(\u_core/u_data/u_ram/_0074_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[27] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0960_  (.D(\u_core/u_data/u_ram/_0073_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[27] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0961_  (.D(\u_core/u_data/u_ram/_0227_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[27] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0962_  (.D(\u_core/u_data/u_ram/_0072_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[26] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0963_  (.D(\u_core/u_data/u_ram/_0071_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[26] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0964_  (.D(\u_core/u_data/u_ram/_0070_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[26] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0965_  (.D(\u_core/u_data/u_ram/_0069_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[26] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0966_  (.D(\u_core/u_data/u_ram/_0068_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[26] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0967_  (.D(\u_core/u_data/u_ram/_0067_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[26] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0968_  (.D(\u_core/u_data/u_ram/_0066_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[26] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0969_  (.D(\u_core/u_data/u_ram/_0228_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[26] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0970_  (.D(\u_core/u_data/u_ram/_0065_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[25] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0971_  (.D(\u_core/u_data/u_ram/_0064_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[25] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0972_  (.D(\u_core/u_data/u_ram/_0063_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[25] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0973_  (.D(\u_core/u_data/u_ram/_0062_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[25] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0974_  (.D(\u_core/u_data/u_ram/_0061_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[25] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0975_  (.D(\u_core/u_data/u_ram/_0060_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[25] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0976_  (.D(\u_core/u_data/u_ram/_0059_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[25] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0977_  (.D(\u_core/u_data/u_ram/_0229_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[25] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0978_  (.D(\u_core/u_data/u_ram/_0058_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[24] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0979_  (.D(\u_core/u_data/u_ram/_0057_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[24] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0980_  (.D(\u_core/u_data/u_ram/_0056_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[24] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0981_  (.D(\u_core/u_data/u_ram/_0055_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[24] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0982_  (.D(\u_core/u_data/u_ram/_0054_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[24] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0983_  (.D(\u_core/u_data/u_ram/_0053_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[24] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0984_  (.D(\u_core/u_data/u_ram/_0052_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[24] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0985_  (.D(\u_core/u_data/u_ram/_0230_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[24] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0986_  (.D(\u_core/u_data/u_ram/_0051_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[23] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0987_  (.D(\u_core/u_data/u_ram/_0050_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[23] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0988_  (.D(\u_core/u_data/u_ram/_0049_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[23] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0989_  (.D(\u_core/u_data/u_ram/_0048_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[23] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0990_  (.D(\u_core/u_data/u_ram/_0047_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[23] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0991_  (.D(\u_core/u_data/u_ram/_0046_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[23] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0992_  (.D(\u_core/u_data/u_ram/_0045_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[23] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0993_  (.D(\u_core/u_data/u_ram/_0231_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[23] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0994_  (.D(\u_core/u_data/u_ram/_0044_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[22] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0995_  (.D(\u_core/u_data/u_ram/_0043_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[22] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0996_  (.D(\u_core/u_data/u_ram/_0042_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[22] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0997_  (.D(\u_core/u_data/u_ram/_0041_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[22] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0998_  (.D(\u_core/u_data/u_ram/_0040_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[22] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_0999_  (.D(\u_core/u_data/u_ram/_0039_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[22] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1000_  (.D(\u_core/u_data/u_ram/_0038_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[22] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1001_  (.D(\u_core/u_data/u_ram/_0232_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[22] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1002_  (.D(\u_core/u_data/u_ram/_0037_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[21] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1003_  (.D(\u_core/u_data/u_ram/_0036_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[21] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1004_  (.D(\u_core/u_data/u_ram/_0035_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[21] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1005_  (.D(\u_core/u_data/u_ram/_0034_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[21] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1006_  (.D(\u_core/u_data/u_ram/_0033_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[21] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1007_  (.D(\u_core/u_data/u_ram/_0032_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[21] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1008_  (.D(\u_core/u_data/u_ram/_0031_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[21] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1009_  (.D(\u_core/u_data/u_ram/_0233_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[21] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1010_  (.D(\u_core/u_data/u_ram/_0030_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[20] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1011_  (.D(\u_core/u_data/u_ram/_0029_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[20] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1012_  (.D(\u_core/u_data/u_ram/_0028_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[20] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1013_  (.D(\u_core/u_data/u_ram/_0027_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[20] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1014_  (.D(\u_core/u_data/u_ram/_0026_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[20] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1015_  (.D(\u_core/u_data/u_ram/_0025_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[20] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1016_  (.D(\u_core/u_data/u_ram/_0024_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[20] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1017_  (.D(\u_core/u_data/u_ram/_0234_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[20] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1018_  (.D(\u_core/u_data/u_ram/_0023_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[19] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1019_  (.D(\u_core/u_data/u_ram/_0022_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[19] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1020_  (.D(\u_core/u_data/u_ram/_0021_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[19] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1021_  (.D(\u_core/u_data/u_ram/_0020_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[19] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1022_  (.D(\u_core/u_data/u_ram/_0019_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[19] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1023_  (.D(\u_core/u_data/u_ram/_0018_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[19] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1024_  (.D(\u_core/u_data/u_ram/_0017_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[19] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1025_  (.D(\u_core/u_data/u_ram/_0235_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[19] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1026_  (.D(\u_core/u_data/u_ram/_0016_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[18] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1027_  (.D(\u_core/u_data/u_ram/_0015_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[18] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1028_  (.D(\u_core/u_data/u_ram/_0014_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[18] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1029_  (.D(\u_core/u_data/u_ram/_0013_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[18] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1030_  (.D(\u_core/u_data/u_ram/_0012_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[18] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1031_  (.D(\u_core/u_data/u_ram/_0011_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[18] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1032_  (.D(\u_core/u_data/u_ram/_0010_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[18] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1033_  (.D(\u_core/u_data/u_ram/_0236_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[18] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1034_  (.D(\u_core/u_data/u_ram/_0009_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[17] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1035_  (.D(\u_core/u_data/u_ram/_0008_ ),
    .CLK(clknet_leaf_20_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[17] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1036_  (.D(\u_core/u_data/u_ram/_0007_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[17] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1037_  (.D(\u_core/u_data/u_ram/_0006_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[17] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1038_  (.D(\u_core/u_data/u_ram/_0005_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[17] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1039_  (.D(\u_core/u_data/u_ram/_0004_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[17] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1040_  (.D(\u_core/u_data/u_ram/_0003_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[17] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1041_  (.D(\u_core/u_data/u_ram/_0237_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[17] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1042_  (.D(\u_core/u_data/u_ram/_0002_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[16] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1043_  (.D(\u_core/u_data/u_ram/_0001_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[16] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1044_  (.D(\u_core/u_data/u_ram/_0000_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[16] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1045_  (.D(\u_core/u_data/u_ram/_0255_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[16] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1046_  (.D(\u_core/u_data/u_ram/_0222_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[16] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1047_  (.D(\u_core/u_data/u_ram/_0221_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[16] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1048_  (.D(\u_core/u_data/u_ram/_0220_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[16] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1049_  (.D(\u_core/u_data/u_ram/_0238_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[16] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1050_  (.D(\u_core/u_data/u_ram/_0219_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[15] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1051_  (.D(\u_core/u_data/u_ram/_0218_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[15] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1052_  (.D(\u_core/u_data/u_ram/_0217_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[15] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1053_  (.D(\u_core/u_data/u_ram/_0216_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[15] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1054_  (.D(\u_core/u_data/u_ram/_0215_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[15] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1055_  (.D(\u_core/u_data/u_ram/_0214_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[15] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1056_  (.D(\u_core/u_data/u_ram/_0213_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[15] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1057_  (.D(\u_core/u_data/u_ram/_0239_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[15] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1058_  (.D(\u_core/u_data/u_ram/_0212_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[14] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1059_  (.D(\u_core/u_data/u_ram/_0211_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[14] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1060_  (.D(\u_core/u_data/u_ram/_0210_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[14] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1061_  (.D(\u_core/u_data/u_ram/_0209_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[14] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1062_  (.D(\u_core/u_data/u_ram/_0208_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[14] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1063_  (.D(\u_core/u_data/u_ram/_0207_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[14] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1064_  (.D(\u_core/u_data/u_ram/_0206_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[14] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1065_  (.D(\u_core/u_data/u_ram/_0240_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[14] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1066_  (.D(\u_core/u_data/u_ram/_0205_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[13] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1067_  (.D(\u_core/u_data/u_ram/_0204_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[13] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1068_  (.D(\u_core/u_data/u_ram/_0203_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[13] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1069_  (.D(\u_core/u_data/u_ram/_0202_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[13] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1070_  (.D(\u_core/u_data/u_ram/_0201_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[13] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1071_  (.D(\u_core/u_data/u_ram/_0200_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[13] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1072_  (.D(\u_core/u_data/u_ram/_0199_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[13] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1073_  (.D(\u_core/u_data/u_ram/_0241_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[13] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1074_  (.D(\u_core/u_data/u_ram/_0198_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[12] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1075_  (.D(\u_core/u_data/u_ram/_0197_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[12] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1076_  (.D(\u_core/u_data/u_ram/_0196_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[12] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1077_  (.D(\u_core/u_data/u_ram/_0195_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[12] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1078_  (.D(\u_core/u_data/u_ram/_0194_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[12] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1079_  (.D(\u_core/u_data/u_ram/_0193_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[12] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1080_  (.D(\u_core/u_data/u_ram/_0192_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[12] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1081_  (.D(\u_core/u_data/u_ram/_0242_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[12] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1082_  (.D(\u_core/u_data/u_ram/_0191_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[11] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1083_  (.D(\u_core/u_data/u_ram/_0190_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[11] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1084_  (.D(\u_core/u_data/u_ram/_0189_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[11] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1085_  (.D(\u_core/u_data/u_ram/_0188_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[11] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1086_  (.D(\u_core/u_data/u_ram/_0187_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[11] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1087_  (.D(\u_core/u_data/u_ram/_0186_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[11] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1088_  (.D(\u_core/u_data/u_ram/_0185_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[11] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1089_  (.D(\u_core/u_data/u_ram/_0243_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[11] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1090_  (.D(\u_core/u_data/u_ram/_0184_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[10] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1091_  (.D(\u_core/u_data/u_ram/_0183_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[10] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1092_  (.D(\u_core/u_data/u_ram/_0182_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[10] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1093_  (.D(\u_core/u_data/u_ram/_0181_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[10] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1094_  (.D(\u_core/u_data/u_ram/_0180_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[10] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1095_  (.D(\u_core/u_data/u_ram/_0179_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[10] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1096_  (.D(\u_core/u_data/u_ram/_0178_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[10] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1097_  (.D(\u_core/u_data/u_ram/_0244_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[10] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1098_  (.D(\u_core/u_data/u_ram/_0177_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[9] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1099_  (.D(\u_core/u_data/u_ram/_0176_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[9] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1100_  (.D(\u_core/u_data/u_ram/_0175_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[9] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1101_  (.D(\u_core/u_data/u_ram/_0174_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[9] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1102_  (.D(\u_core/u_data/u_ram/_0173_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[9] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1103_  (.D(\u_core/u_data/u_ram/_0172_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[9] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1104_  (.D(\u_core/u_data/u_ram/_0171_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[9] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1105_  (.D(\u_core/u_data/u_ram/_0245_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[9] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1106_  (.D(\u_core/u_data/u_ram/_0170_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[8] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1107_  (.D(\u_core/u_data/u_ram/_0169_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[8] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1108_  (.D(\u_core/u_data/u_ram/_0168_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[8] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1109_  (.D(\u_core/u_data/u_ram/_0167_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[8] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1110_  (.D(\u_core/u_data/u_ram/_0166_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[8] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1111_  (.D(\u_core/u_data/u_ram/_0165_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[8] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1112_  (.D(\u_core/u_data/u_ram/_0164_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[8] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1113_  (.D(\u_core/u_data/u_ram/_0246_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[8] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1114_  (.D(\u_core/u_data/u_ram/_0163_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[7] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1115_  (.D(\u_core/u_data/u_ram/_0162_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[7] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1116_  (.D(\u_core/u_data/u_ram/_0161_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[7] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1117_  (.D(\u_core/u_data/u_ram/_0160_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[7] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1118_  (.D(\u_core/u_data/u_ram/_0159_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[7] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1119_  (.D(\u_core/u_data/u_ram/_0158_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[7] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1120_  (.D(\u_core/u_data/u_ram/_0157_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[7] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1121_  (.D(\u_core/u_data/u_ram/_0247_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[7] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1122_  (.D(\u_core/u_data/u_ram/_0156_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[6] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1123_  (.D(\u_core/u_data/u_ram/_0155_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[6] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1124_  (.D(\u_core/u_data/u_ram/_0154_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[6] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1125_  (.D(\u_core/u_data/u_ram/_0153_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[6] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1126_  (.D(\u_core/u_data/u_ram/_0152_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[6] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1127_  (.D(\u_core/u_data/u_ram/_0151_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[6] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1128_  (.D(\u_core/u_data/u_ram/_0150_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[6] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1129_  (.D(\u_core/u_data/u_ram/_0248_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[6] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1130_  (.D(\u_core/u_data/u_ram/_0149_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[5] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1131_  (.D(\u_core/u_data/u_ram/_0148_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[5] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1132_  (.D(\u_core/u_data/u_ram/_0147_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[5] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1133_  (.D(\u_core/u_data/u_ram/_0146_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[5] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1134_  (.D(\u_core/u_data/u_ram/_0145_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[5] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1135_  (.D(\u_core/u_data/u_ram/_0144_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[5] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1136_  (.D(\u_core/u_data/u_ram/_0143_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[5] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1137_  (.D(\u_core/u_data/u_ram/_0249_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[5] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1138_  (.D(\u_core/u_data/u_ram/_0142_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[4] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1139_  (.D(\u_core/u_data/u_ram/_0141_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[4] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1140_  (.D(\u_core/u_data/u_ram/_0140_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[4] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1141_  (.D(\u_core/u_data/u_ram/_0139_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[4] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1142_  (.D(\u_core/u_data/u_ram/_0138_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[4] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1143_  (.D(\u_core/u_data/u_ram/_0137_ ),
    .CLK(clknet_leaf_13_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[4] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1144_  (.D(\u_core/u_data/u_ram/_0136_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[4] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1145_  (.D(\u_core/u_data/u_ram/_0250_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[4] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1146_  (.D(\u_core/u_data/u_ram/_0135_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[3] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1147_  (.D(\u_core/u_data/u_ram/_0134_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[3] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1148_  (.D(\u_core/u_data/u_ram/_0133_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[3] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1149_  (.D(\u_core/u_data/u_ram/_0132_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[3] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1150_  (.D(\u_core/u_data/u_ram/_0131_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[3] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1151_  (.D(\u_core/u_data/u_ram/_0130_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[3] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1152_  (.D(\u_core/u_data/u_ram/_0129_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[3] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1153_  (.D(\u_core/u_data/u_ram/_0251_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[3] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1154_  (.D(\u_core/u_data/u_ram/_0128_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[2] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1155_  (.D(\u_core/u_data/u_ram/_0127_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[2] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1156_  (.D(\u_core/u_data/u_ram/_0126_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[2] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1157_  (.D(\u_core/u_data/u_ram/_0125_ ),
    .CLK(clknet_leaf_18_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[2] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1158_  (.D(\u_core/u_data/u_ram/_0124_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[2] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1159_  (.D(\u_core/u_data/u_ram/_0123_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[2] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1160_  (.D(\u_core/u_data/u_ram/_0122_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[2] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1161_  (.D(\u_core/u_data/u_ram/_0252_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[2] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1162_  (.D(\u_core/u_data/u_ram/_0121_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[1] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1163_  (.D(\u_core/u_data/u_ram/_0120_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[1] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1164_  (.D(\u_core/u_data/u_ram/_0119_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[1] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1165_  (.D(\u_core/u_data/u_ram/_0118_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[1] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1166_  (.D(\u_core/u_data/u_ram/_0117_ ),
    .CLK(clknet_leaf_11_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[1] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1167_  (.D(\u_core/u_data/u_ram/_0116_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[1] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1168_  (.D(\u_core/u_data/u_ram/_0115_ ),
    .CLK(clknet_leaf_12_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[1] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1169_  (.D(\u_core/u_data/u_ram/_0253_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[1] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1170_  (.D(\u_core/u_data/u_ram/_0114_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[0] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1171_  (.D(\u_core/u_data/u_ram/_0113_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[0] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1172_  (.D(\u_core/u_data/u_ram/_0112_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[0] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1173_  (.D(\u_core/u_data/u_ram/_0111_ ),
    .CLK(clknet_leaf_16_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[0] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1174_  (.D(\u_core/u_data/u_ram/_0110_ ),
    .CLK(clknet_leaf_19_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[0] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1175_  (.D(\u_core/u_data/u_ram/_0109_ ),
    .CLK(clknet_leaf_9_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[0] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1176_  (.D(\u_core/u_data/u_ram/_0108_ ),
    .CLK(clknet_leaf_17_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[0] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_data/u_ram/_1177_  (.D(\u_core/u_data/u_ram/_0254_ ),
    .CLK(clknet_leaf_10_clk_regs),
    .Q(\u_core/u_data/u_ram/mem[0] [7]));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place105  (.I(\u_core/u_data/u_ram/_0291_ ),
    .Z(\u_core/u_data/u_ram/net105 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place106  (.I(\u_core/u_data/u_ram/_0288_ ),
    .Z(\u_core/u_data/u_ram/net106 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place107  (.I(\u_core/u_data/u_ram/_0285_ ),
    .Z(\u_core/u_data/u_ram/net107 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place108  (.I(\u_core/u_data/u_ram/net110 ),
    .Z(\u_core/u_data/u_ram/net108 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place109  (.I(\u_core/u_data/u_ram/net110 ),
    .Z(\u_core/u_data/u_ram/net109 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place110  (.I(\u_core/u_data/u_ram/_0281_ ),
    .Z(\u_core/u_data/u_ram/net110 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place111  (.I(\u_core/u_data/u_ram/net112 ),
    .Z(\u_core/u_data/u_ram/net111 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place112  (.I(\u_core/u_data/u_ram/_0271_ ),
    .Z(\u_core/u_data/u_ram/net112 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place113  (.I(\u_core/u_data/u_ram/_0264_ ),
    .Z(\u_core/u_data/u_ram/net113 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place114  (.I(\u_core/u_data/u_ram/_0264_ ),
    .Z(\u_core/u_data/u_ram/net114 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place123  (.I(\u_core/u_data/u_ram/net124 ),
    .Z(\u_core/u_data/u_ram/net123 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place124  (.I(\u_core/u_data/u_ram/_0276_ ),
    .Z(\u_core/u_data/u_ram/net124 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place125  (.I(\u_core/u_data/u_ram/net126 ),
    .Z(\u_core/u_data/u_ram/net125 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place126  (.I(\u_core/u_data/u_ram/_0256_ ),
    .Z(\u_core/u_data/u_ram/net126 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place136  (.I(io_addr_0143),
    .Z(\u_core/u_data/u_ram/net136 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place138  (.I(io_addr_0143),
    .Z(\u_core/u_data/u_ram/net138 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place139  (.I(net194),
    .Z(\u_core/u_data/u_ram/net139 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place140  (.I(io_addr_0143),
    .Z(\u_core/u_data/u_ram/net140 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place141  (.I(\u_core/u_data/u_ram/net142 ),
    .Z(\u_core/u_data/u_ram/net141 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_8 \u_core/u_data/u_ram/place142  (.I(io_addr_0143),
    .Z(\u_core/u_data/u_ram/net142 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_8 \u_core/u_data/u_ram/place145  (.I(io_addr_1150),
    .Z(\u_core/u_data/u_ram/net145 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_8 \u_core/u_data/u_ram/place146  (.I(io_addr_1150),
    .Z(\u_core/u_data/u_ram/net146 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place147  (.I(net189),
    .Z(\u_core/u_data/u_ram/net147 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place148  (.I(net190),
    .Z(\u_core/u_data/u_ram/net148 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_data/u_ram/place149  (.I(net189),
    .Z(\u_core/u_data/u_ram/net149 ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_fetch/_107_  (.I0(q[6]),
    .I1(q[14]),
    .I2(q[22]),
    .I3(q[30]),
    .S0(\u_core/u_fetch/byte_lane [0]),
    .S1(\u_core/u_fetch/byte_lane [1]),
    .Z(\u_core/u_fetch/_034_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_108_  (.I0(\u_core/u_fetch/_034_ ),
    .I1(\u_core/u_fetch/nvm_byte [6]),
    .S(\u_core/u_fetch/nvm_then ),
    .Z(\u_core/byte_data [6]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_fetch/_109_  (.I0(q[5]),
    .I1(q[13]),
    .I2(q[21]),
    .I3(q[29]),
    .S0(\u_core/u_fetch/byte_lane [0]),
    .S1(\u_core/u_fetch/byte_lane [1]),
    .Z(\u_core/u_fetch/_035_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_110_  (.I0(\u_core/u_fetch/_035_ ),
    .I1(\u_core/u_fetch/nvm_byte [5]),
    .S(\u_core/u_fetch/nvm_then ),
    .Z(\u_core/byte_data [5]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_fetch/_111_  (.I0(q[4]),
    .I1(q[12]),
    .I2(q[20]),
    .I3(q[28]),
    .S0(\u_core/u_fetch/byte_lane [0]),
    .S1(\u_core/u_fetch/byte_lane [1]),
    .Z(\u_core/u_fetch/_036_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_112_  (.I0(\u_core/u_fetch/_036_ ),
    .I1(\u_core/u_fetch/nvm_byte [4]),
    .S(\u_core/u_fetch/nvm_then ),
    .Z(\u_core/byte_data [4]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_fetch/_113_  (.I0(q[3]),
    .I1(q[11]),
    .I2(q[19]),
    .I3(q[27]),
    .S0(\u_core/u_fetch/byte_lane [0]),
    .S1(\u_core/u_fetch/byte_lane [1]),
    .Z(\u_core/u_fetch/_037_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_114_  (.I0(\u_core/u_fetch/_037_ ),
    .I1(\u_core/u_fetch/nvm_byte [3]),
    .S(\u_core/u_fetch/nvm_then ),
    .Z(\u_core/byte_data [3]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_fetch/_115_  (.I0(q[2]),
    .I1(q[10]),
    .I2(q[18]),
    .I3(q[26]),
    .S0(\u_core/u_fetch/byte_lane [0]),
    .S1(\u_core/u_fetch/byte_lane [1]),
    .Z(\u_core/u_fetch/_038_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_116_  (.I0(\u_core/u_fetch/_038_ ),
    .I1(\u_core/u_fetch/nvm_byte [2]),
    .S(\u_core/u_fetch/nvm_then ),
    .Z(\u_core/byte_data [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_fetch/_117_  (.I0(q[1]),
    .I1(q[9]),
    .I2(q[17]),
    .I3(q[25]),
    .S0(\u_core/u_fetch/byte_lane [0]),
    .S1(\u_core/u_fetch/byte_lane [1]),
    .Z(\u_core/u_fetch/_039_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_118_  (.I0(\u_core/u_fetch/_039_ ),
    .I1(\u_core/u_fetch/nvm_byte [1]),
    .S(\u_core/u_fetch/nvm_then ),
    .Z(\u_core/byte_data [1]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_fetch/_119_  (.I0(q[0]),
    .I1(q[8]),
    .I2(q[16]),
    .I3(q[24]),
    .S0(\u_core/u_fetch/byte_lane [0]),
    .S1(\u_core/u_fetch/byte_lane [1]),
    .Z(\u_core/u_fetch/_040_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_120_  (.I0(\u_core/u_fetch/_040_ ),
    .I1(\u_core/u_fetch/nvm_byte [0]),
    .S(\u_core/u_fetch/nvm_then ),
    .Z(\u_core/byte_data [0]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_122_  (.I0(q[14]),
    .I1(q[30]),
    .S(trace_pc_0),
    .Z(\u_core/instr [14]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_123_  (.I0(q[13]),
    .I1(q[29]),
    .S(trace_pc_0),
    .Z(\u_core/instr [13]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_124_  (.I0(q[12]),
    .I1(q[28]),
    .S(trace_pc_0),
    .Z(\u_core/instr [12]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_125_  (.I0(q[11]),
    .I1(q[27]),
    .S(trace_pc_0),
    .Z(\u_core/instr [11]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_126_  (.I0(q[10]),
    .I1(q[26]),
    .S(trace_pc_0),
    .Z(\u_core/instr [10]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_127_  (.I0(q[9]),
    .I1(q[25]),
    .S(trace_pc_0),
    .Z(\u_core/instr [9]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_128_  (.I0(q[8]),
    .I1(q[24]),
    .S(trace_pc_0),
    .Z(\u_core/instr [8]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_129_  (.I0(q[7]),
    .I1(q[23]),
    .S(trace_pc_0),
    .Z(\u_core/instr [7]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_130_  (.I0(q[6]),
    .I1(q[22]),
    .S(trace_pc_0),
    .Z(\u_core/instr [6]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_131_  (.I0(q[5]),
    .I1(q[21]),
    .S(trace_pc_0),
    .Z(\u_core/instr [5]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_132_  (.I0(q[4]),
    .I1(q[20]),
    .S(trace_pc_0),
    .Z(\u_core/instr [4]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_133_  (.I0(q[3]),
    .I1(q[19]),
    .S(trace_pc_0),
    .Z(\u_core/instr [3]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_134_  (.I0(q[2]),
    .I1(q[18]),
    .S(trace_pc_0),
    .Z(\u_core/instr [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_135_  (.I0(q[1]),
    .I1(q[17]),
    .S(trace_pc_0),
    .Z(\u_core/instr [1]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_136_  (.I0(q[0]),
    .I1(q[16]),
    .S(trace_pc_0),
    .Z(\u_core/instr [0]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_137_  (.I0(\u_core/fetch_pc [7]),
    .I1(\u_core/byte_addr [8]),
    .S(\u_core/u_fetch/net100 ),
    .Z(addr[6]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_138_  (.I0(\u_core/fetch_pc [6]),
    .I1(\u_core/byte_addr [7]),
    .S(\u_core/u_fetch/net100 ),
    .Z(addr[5]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_139_  (.I0(\u_core/fetch_pc [5]),
    .I1(\u_core/byte_addr [6]),
    .S(\u_core/u_fetch/net100 ),
    .Z(addr[4]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_140_  (.I0(\u_core/fetch_pc [4]),
    .I1(io_addr_5),
    .S(\u_core/u_fetch/net100 ),
    .Z(addr[3]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_141_  (.I0(\u_core/fetch_pc [3]),
    .I1(io_addr_4152),
    .S(\u_core/u_fetch/net100 ),
    .Z(addr[2]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_142_  (.I0(\u_core/fetch_pc [2]),
    .I1(io_addr_3),
    .S(\u_core/u_fetch/net100 ),
    .Z(addr[1]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_143_  (.I0(\u_core/fetch_pc [1]),
    .I1(net195),
    .S(\u_core/u_fetch/net100 ),
    .Z(addr[0]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_fetch/_144_  (.I0(q[7]),
    .I1(q[23]),
    .I2(q[15]),
    .I3(q[31]),
    .S0(\u_core/u_fetch/byte_lane [1]),
    .S1(\u_core/u_fetch/byte_lane [0]),
    .Z(\u_core/u_fetch/_042_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_145_  (.I0(\u_core/u_fetch/_042_ ),
    .I1(\u_core/u_fetch/nvm_byte [7]),
    .S(\u_core/u_fetch/nvm_then ),
    .Z(\u_core/byte_data [7]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_146_  (.I0(q[15]),
    .I1(q[31]),
    .S(trace_pc_0),
    .Z(\u_core/instr [15]));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_147_  (.I0(\u_core/fetch_pc [8]),
    .I1(\u_core/byte_addr [9]),
    .S(\u_core/u_fetch/net100 ),
    .Z(addr[7]));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_fetch/_148_  (.A1(_041_),
    .A2(\u_core/_001_ ),
    .ZN(\u_core/u_fetch/_043_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_149_  (.A1(rst_n),
    .A2(\u_core/u_fetch/_043_ ),
    .ZN(\u_core/u_fetch/_044_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_fetch/_150_  (.A1(\u_core/byte_nvm ),
    .A2(\u_core/u_fetch/_044_ ),
    .Z(cen));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_151_  (.I(\u_core/u_fetch/net100 ),
    .ZN(\u_core/u_fetch/_045_ ));
 gf180mcu_fd_sc_mcu9t5v0__inv_1 \u_core/u_fetch/_152_  (.I(\u_core/net99 ),
    .ZN(\u_core/u_fetch/_046_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand4_1 \u_core/u_fetch/_153_  (.A1(\u_core/u_fetch/_045_ ),
    .A2(\u_core/u_fetch/_046_ ),
    .A3(rst_n),
    .A4(\u_core/u_fetch/_043_ ),
    .ZN(\u_core/u_fetch/_047_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_154_  (.I0(\u_core/fetch_pc [3]),
    .I1(trace_pc_3),
    .S(\u_core/u_fetch/_047_ ),
    .Z(\u_core/u_fetch/_000_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_155_  (.I0(\u_core/fetch_pc [2]),
    .I1(trace_pc_2),
    .S(\u_core/u_fetch/_047_ ),
    .Z(\u_core/u_fetch/_001_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_156_  (.I0(\u_core/fetch_pc [1]),
    .I1(trace_pc_1),
    .S(\u_core/u_fetch/_047_ ),
    .Z(\u_core/u_fetch/_002_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_157_  (.I0(\u_core/fetch_pc [0]),
    .I1(trace_pc_0),
    .S(\u_core/u_fetch/_047_ ),
    .Z(\u_core/u_fetch/_003_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_fetch/_158_  (.A1(\u_core/byte_nvm ),
    .A2(rst_n),
    .A3(\u_core/u_fetch/_043_ ),
    .ZN(\u_core/u_fetch/_048_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_159_  (.I0(_003_),
    .I1(\u_core/u_fetch/nvm_byte [3]),
    .S(\u_core/u_fetch/_048_ ),
    .Z(\u_core/u_fetch/_004_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_160_  (.I0(_002_),
    .I1(\u_core/u_fetch/nvm_byte [2]),
    .S(\u_core/u_fetch/_048_ ),
    .Z(\u_core/u_fetch/_005_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_161_  (.I0(_001_),
    .I1(\u_core/u_fetch/nvm_byte [1]),
    .S(\u_core/u_fetch/_048_ ),
    .Z(\u_core/u_fetch/_006_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_162_  (.I(\u_core/fetch_pc [7]),
    .ZN(\u_core/u_fetch/_049_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_fetch/_163_  (.A1(\u_core/u_fetch/_045_ ),
    .A2(\u_core/net99 ),
    .B(\u_core/u_fetch/_043_ ),
    .ZN(\u_core/u_fetch/_050_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_fetch/_164_  (.A1(\u_core/fetch_pc [0]),
    .A2(\u_core/fetch_pc [1]),
    .A3(\u_core/fetch_pc [2]),
    .A4(\u_core/fetch_pc [3]),
    .Z(\u_core/u_fetch/_051_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_fetch/_165_  (.A1(\u_core/fetch_pc [4]),
    .A2(\u_core/fetch_pc [5]),
    .A3(\u_core/fetch_pc [6]),
    .A4(\u_core/u_fetch/_051_ ),
    .Z(\u_core/u_fetch/_052_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_fetch/_166_  (.A1(\u_core/fetch_pc [7]),
    .A2(\u_core/u_fetch/_052_ ),
    .B(\u_core/net99 ),
    .ZN(\u_core/u_fetch/_053_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai22_1 \u_core/u_fetch/_167_  (.A1(\u_core/fetch_pc [7]),
    .A2(\u_core/u_fetch/_052_ ),
    .B1(\u_core/u_fetch/_053_ ),
    .B2(\u_core/u_fetch/_050_ ),
    .ZN(\u_core/u_fetch/_054_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_169_  (.A1(\u_core/target [7]),
    .A2(\u_core/net99 ),
    .ZN(\u_core/u_fetch/_056_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_170_  (.I(rst_n),
    .ZN(\u_core/u_fetch/_057_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi221_1 \u_core/u_fetch/_171_  (.A1(\u_core/u_fetch/_049_ ),
    .A2(\u_core/u_fetch/_050_ ),
    .B1(\u_core/u_fetch/_054_ ),
    .B2(\u_core/u_fetch/_056_ ),
    .C(\u_core/u_fetch/_057_ ),
    .ZN(\u_core/u_fetch/_007_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_fetch/_172_  (.A1(\u_core/net99 ),
    .A2(\u_core/u_fetch/_052_ ),
    .ZN(\u_core/u_fetch/_058_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_fetch/_173_  (.A1(\u_core/net99 ),
    .A2(\u_core/target [6]),
    .B(\u_core/u_fetch/_050_ ),
    .C(\u_core/u_fetch/_058_ ),
    .ZN(\u_core/u_fetch/_059_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_fetch/_174_  (.A1(\u_core/u_fetch/net100 ),
    .A2(\u_core/u_fetch/_046_ ),
    .B(\u_core/_001_ ),
    .C(_041_),
    .ZN(\u_core/u_fetch/_060_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_fetch/_175_  (.A1(\u_core/fetch_pc [4]),
    .A2(\u_core/fetch_pc [5]),
    .A3(\u_core/u_fetch/_051_ ),
    .ZN(\u_core/u_fetch/_061_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_176_  (.A1(\u_core/u_fetch/_046_ ),
    .A2(\u_core/u_fetch/_061_ ),
    .ZN(\u_core/u_fetch/_062_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_fetch/_177_  (.A1(\u_core/u_fetch/_060_ ),
    .A2(\u_core/u_fetch/_062_ ),
    .B(\u_core/fetch_pc [6]),
    .ZN(\u_core/u_fetch/_063_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor3_1 \u_core/u_fetch/_178_  (.A1(\u_core/u_fetch/_057_ ),
    .A2(\u_core/u_fetch/_059_ ),
    .A3(\u_core/u_fetch/_063_ ),
    .ZN(\u_core/u_fetch/_008_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_179_  (.I(\u_core/fetch_pc [5]),
    .ZN(\u_core/u_fetch/_064_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_fetch/_180_  (.A1(\u_core/fetch_pc [4]),
    .A2(\u_core/u_fetch/_051_ ),
    .B(\u_core/net99 ),
    .ZN(\u_core/u_fetch/_065_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_fetch/_181_  (.A1(\u_core/u_fetch/_050_ ),
    .A2(\u_core/u_fetch/_065_ ),
    .Z(\u_core/u_fetch/_066_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_fetch/_182_  (.A1(\u_core/u_fetch/_046_ ),
    .A2(\u_core/u_fetch/_061_ ),
    .Z(\u_core/u_fetch/_067_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_fetch/_183_  (.A1(\u_core/net99 ),
    .A2(\u_core/target [5]),
    .B(\u_core/u_fetch/_050_ ),
    .C(\u_core/u_fetch/_067_ ),
    .ZN(\u_core/u_fetch/_068_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_fetch/_184_  (.A1(\u_core/u_fetch/_064_ ),
    .A2(\u_core/u_fetch/_066_ ),
    .B(\u_core/u_fetch/_068_ ),
    .C(\u_core/u_fetch/_057_ ),
    .ZN(\u_core/u_fetch/_009_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_185_  (.I(\u_core/fetch_pc [4]),
    .ZN(\u_core/u_fetch/_069_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_186_  (.A1(\u_core/u_fetch/_069_ ),
    .A2(\u_core/u_fetch/_051_ ),
    .ZN(\u_core/u_fetch/_070_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_fetch/_187_  (.A1(\u_core/u_fetch/_046_ ),
    .A2(\u_core/target [4]),
    .ZN(\u_core/u_fetch/_071_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_fetch/_188_  (.A1(\u_core/u_fetch/_046_ ),
    .A2(\u_core/u_fetch/_070_ ),
    .B(\u_core/u_fetch/_071_ ),
    .C(\u_core/u_fetch/_050_ ),
    .ZN(\u_core/u_fetch/_072_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_fetch/_189_  (.A1(\u_core/fetch_pc [4]),
    .A2(\u_core/u_fetch/_066_ ),
    .B(\u_core/u_fetch/_072_ ),
    .ZN(\u_core/u_fetch/_073_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_fetch/_190_  (.A1(\u_core/u_fetch/_057_ ),
    .A2(\u_core/u_fetch/_073_ ),
    .ZN(\u_core/u_fetch/_010_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_fetch/_191_  (.A1(\u_core/fetch_pc [0]),
    .A2(\u_core/fetch_pc [1]),
    .A3(\u_core/fetch_pc [2]),
    .ZN(\u_core/u_fetch/_074_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_192_  (.A1(\u_core/u_fetch/_046_ ),
    .A2(\u_core/u_fetch/_074_ ),
    .ZN(\u_core/u_fetch/_075_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_fetch/_193_  (.A1(\u_core/u_fetch/_060_ ),
    .A2(\u_core/u_fetch/_075_ ),
    .Z(\u_core/u_fetch/_076_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_194_  (.A1(\u_core/net99 ),
    .A2(\u_core/target [3]),
    .ZN(\u_core/u_fetch/_077_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_fetch/_195_  (.A1(\u_core/net99 ),
    .A2(\u_core/u_fetch/_051_ ),
    .B(\u_core/u_fetch/_060_ ),
    .C(\u_core/u_fetch/_077_ ),
    .ZN(\u_core/u_fetch/_078_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_fetch/_196_  (.A1(\u_core/fetch_pc [3]),
    .A2(\u_core/u_fetch/_076_ ),
    .B(\u_core/u_fetch/_078_ ),
    .C(rst_n),
    .ZN(\u_core/u_fetch/_079_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_197_  (.I(\u_core/u_fetch/_079_ ),
    .ZN(\u_core/u_fetch/_011_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_198_  (.I(\u_core/fetch_pc [8]),
    .ZN(\u_core/u_fetch/_080_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_fetch/_199_  (.A1(\u_core/u_fetch/_053_ ),
    .A2(\u_core/u_fetch/_050_ ),
    .B(\u_core/u_fetch/_080_ ),
    .ZN(\u_core/u_fetch/_081_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_fetch/_200_  (.A1(\u_core/u_fetch/_046_ ),
    .A2(\u_core/target [8]),
    .ZN(\u_core/u_fetch/_082_ ));
 gf180mcu_fd_sc_mcu9t5v0__and4_1 \u_core/u_fetch/_201_  (.A1(\u_core/fetch_pc [8]),
    .A2(\u_core/fetch_pc [7]),
    .A3(\u_core/u_fetch/_046_ ),
    .A4(\u_core/u_fetch/_052_ ),
    .Z(\u_core/u_fetch/_083_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_fetch/_202_  (.A1(\u_core/u_fetch/_082_ ),
    .A2(\u_core/u_fetch/_083_ ),
    .B(\u_core/u_fetch/_060_ ),
    .ZN(\u_core/u_fetch/_084_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_fetch/_203_  (.A1(rst_n),
    .A2(\u_core/u_fetch/_081_ ),
    .A3(\u_core/u_fetch/_084_ ),
    .Z(\u_core/u_fetch/_012_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_204_  (.I0(\u_core/fetch_pc [8]),
    .I1(trace_pc_8),
    .S(\u_core/u_fetch/_047_ ),
    .Z(\u_core/u_fetch/_013_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_205_  (.A1(\u_core/fetch_pc [0]),
    .A2(\u_core/fetch_pc [1]),
    .ZN(\u_core/u_fetch/_085_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_fetch/_206_  (.A1(\u_core/u_fetch/_046_ ),
    .A2(\u_core/u_fetch/_085_ ),
    .B(\u_core/u_fetch/_050_ ),
    .ZN(\u_core/u_fetch/_086_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_207_  (.A1(\u_core/net99 ),
    .A2(\u_core/target [2]),
    .ZN(\u_core/u_fetch/_087_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_fetch/_208_  (.A1(\u_core/u_fetch/_060_ ),
    .A2(\u_core/u_fetch/_075_ ),
    .A3(\u_core/u_fetch/_087_ ),
    .ZN(\u_core/u_fetch/_088_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_fetch/_209_  (.A1(\u_core/fetch_pc [2]),
    .A2(\u_core/u_fetch/_086_ ),
    .B(\u_core/u_fetch/_088_ ),
    .C(rst_n),
    .ZN(\u_core/u_fetch/_089_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_210_  (.I(\u_core/u_fetch/_089_ ),
    .ZN(\u_core/u_fetch/_014_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_211_  (.A1(\u_core/net99 ),
    .A2(\u_core/target [1]),
    .ZN(\u_core/u_fetch/_090_ ));
 gf180mcu_fd_sc_mcu9t5v0__or2_1 \u_core/u_fetch/_212_  (.A1(\u_core/fetch_pc [0]),
    .A2(\u_core/net99 ),
    .Z(\u_core/u_fetch/_091_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_fetch/_213_  (.A1(\u_core/u_fetch/_060_ ),
    .A2(\u_core/u_fetch/_091_ ),
    .B(\u_core/fetch_pc [1]),
    .ZN(\u_core/u_fetch/_092_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi211_1 \u_core/u_fetch/_214_  (.A1(\u_core/u_fetch/_086_ ),
    .A2(\u_core/u_fetch/_090_ ),
    .B(\u_core/u_fetch/_092_ ),
    .C(\u_core/u_fetch/_057_ ),
    .ZN(\u_core/u_fetch/_015_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_fetch/_215_  (.A1(\u_core/u_fetch/_057_ ),
    .A2(\u_core/u_fetch/_043_ ),
    .ZN(\u_core/u_fetch/_093_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_216_  (.A1(\u_core/instr_valid ),
    .A2(\u_core/u_fetch/_093_ ),
    .ZN(\u_core/u_fetch/_094_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_217_  (.A1(\u_core/u_fetch/_047_ ),
    .A2(\u_core/u_fetch/_094_ ),
    .ZN(\u_core/u_fetch/_016_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_218_  (.A1(\u_core/byte_valid ),
    .A2(\u_core/u_fetch/_093_ ),
    .ZN(\u_core/u_fetch/_095_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_fetch/_219_  (.A1(\u_core/u_fetch/_045_ ),
    .A2(\u_core/u_fetch/_044_ ),
    .B(\u_core/u_fetch/_095_ ),
    .ZN(\u_core/u_fetch/_017_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_220_  (.A1(\u_core/net99 ),
    .A2(\u_core/target [0]),
    .ZN(\u_core/u_fetch/_096_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_fetch/_221_  (.A1(\u_core/u_fetch/_060_ ),
    .A2(\u_core/u_fetch/_091_ ),
    .A3(\u_core/u_fetch/_096_ ),
    .ZN(\u_core/u_fetch/_097_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai211_1 \u_core/u_fetch/_222_  (.A1(\u_core/fetch_pc [0]),
    .A2(\u_core/u_fetch/_060_ ),
    .B(\u_core/u_fetch/_097_ ),
    .C(rst_n),
    .ZN(\u_core/u_fetch/_098_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_223_  (.I(\u_core/u_fetch/_098_ ),
    .ZN(\u_core/u_fetch/_018_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_224_  (.I0(\u_core/net144 ),
    .I1(\u_core/u_fetch/byte_lane [1]),
    .S(\u_core/u_fetch/_044_ ),
    .Z(\u_core/u_fetch/_019_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_225_  (.I0(_000_),
    .I1(\u_core/u_fetch/nvm_byte [0]),
    .S(\u_core/u_fetch/_048_ ),
    .Z(\u_core/u_fetch/_020_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_fetch/_226_  (.A1(_041_),
    .A2(\u_core/_001_ ),
    .B(rst_n),
    .ZN(\u_core/u_fetch/_099_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_fetch/_227_  (.I(\u_core/waited [0]),
    .ZN(\u_core/u_fetch/_100_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_fetch/_228_  (.A1(\u_core/u_fetch/_100_ ),
    .A2(_041_),
    .ZN(\u_core/u_fetch/_101_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_229_  (.A1(\u_core/waited [1]),
    .A2(\u_core/u_fetch/_101_ ),
    .ZN(\u_core/u_fetch/_102_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_fetch/_230_  (.A1(\u_core/waited [2]),
    .A2(\u_core/u_fetch/_102_ ),
    .Z(\u_core/u_fetch/_103_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_fetch/_231_  (.A1(\u_core/u_fetch/_099_ ),
    .A2(\u_core/u_fetch/_103_ ),
    .ZN(\u_core/u_fetch/_021_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_232_  (.I0(_006_),
    .I1(\u_core/u_fetch/nvm_byte [6]),
    .S(\u_core/u_fetch/_048_ ),
    .Z(\u_core/u_fetch/_022_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_233_  (.I0(_005_),
    .I1(\u_core/u_fetch/nvm_byte [5]),
    .S(\u_core/u_fetch/_048_ ),
    .Z(\u_core/u_fetch/_023_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_234_  (.A1(\u_core/u_fetch/nvm_then ),
    .A2(\u_core/u_fetch/_093_ ),
    .ZN(\u_core/u_fetch/_104_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_fetch/_235_  (.A1(\u_core/u_fetch/_048_ ),
    .A2(\u_core/u_fetch/_104_ ),
    .ZN(\u_core/u_fetch/_024_ ));
 gf180mcu_fd_sc_mcu9t5v0__oai21_1 \u_core/u_fetch/_236_  (.A1(\u_core/waited [1]),
    .A2(\u_core/u_fetch/_101_ ),
    .B(\u_core/u_fetch/_093_ ),
    .ZN(\u_core/u_fetch/_105_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi21_1 \u_core/u_fetch/_237_  (.A1(\u_core/waited [1]),
    .A2(\u_core/u_fetch/_101_ ),
    .B(\u_core/u_fetch/_105_ ),
    .ZN(\u_core/u_fetch/_025_ ));
 gf180mcu_fd_sc_mcu9t5v0__xor2_1 \u_core/u_fetch/_238_  (.A1(\u_core/waited [0]),
    .A2(_041_),
    .Z(\u_core/u_fetch/_106_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_fetch/_239_  (.A1(\u_core/u_fetch/_099_ ),
    .A2(\u_core/u_fetch/_106_ ),
    .ZN(\u_core/u_fetch/_026_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_240_  (.I0(_007_),
    .I1(\u_core/u_fetch/nvm_byte [7]),
    .S(\u_core/u_fetch/_048_ ),
    .Z(\u_core/u_fetch/_027_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_241_  (.I0(\u_core/net137 ),
    .I1(\u_core/u_fetch/byte_lane [0]),
    .S(\u_core/u_fetch/_044_ ),
    .Z(\u_core/u_fetch/_028_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_242_  (.I0(_004_),
    .I1(\u_core/u_fetch/nvm_byte [4]),
    .S(\u_core/u_fetch/_048_ ),
    .Z(\u_core/u_fetch/_029_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_243_  (.I0(\u_core/fetch_pc [7]),
    .I1(trace_pc_7),
    .S(\u_core/u_fetch/_047_ ),
    .Z(\u_core/u_fetch/_030_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_244_  (.I0(\u_core/fetch_pc [6]),
    .I1(trace_pc_6),
    .S(\u_core/u_fetch/_047_ ),
    .Z(\u_core/u_fetch/_031_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_245_  (.I0(\u_core/fetch_pc [5]),
    .I1(trace_pc_5),
    .S(\u_core/u_fetch/_047_ ),
    .Z(\u_core/u_fetch/_032_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_fetch/_246_  (.I0(\u_core/fetch_pc [4]),
    .I1(trace_pc_4),
    .S(\u_core/u_fetch/_047_ ),
    .Z(\u_core/u_fetch/_033_ ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_247_  (.D(\u_core/u_fetch/_017_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/byte_valid ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_248_  (.D(\u_core/u_fetch/_026_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/waited [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_249_  (.D(\u_core/u_fetch/_025_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/waited [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_250_  (.D(\u_core/u_fetch/_021_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/waited [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_251_  (.D(\u_core/u_fetch/_018_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/fetch_pc [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_252_  (.D(\u_core/u_fetch/_015_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/fetch_pc [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_253_  (.D(\u_core/u_fetch/_014_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/fetch_pc [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_254_  (.D(\u_core/u_fetch/_011_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(\u_core/fetch_pc [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_255_  (.D(\u_core/u_fetch/_010_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/fetch_pc [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_256_  (.D(\u_core/u_fetch/_009_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/fetch_pc [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_257_  (.D(\u_core/u_fetch/_008_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(\u_core/fetch_pc [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_258_  (.D(\u_core/u_fetch/_007_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/fetch_pc [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_259_  (.D(\u_core/u_fetch/_012_ ),
    .CLK(clknet_leaf_15_clk_regs),
    .Q(\u_core/fetch_pc [8]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_260_  (.D(\u_core/u_fetch/_003_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(trace_pc_0));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_261_  (.D(\u_core/u_fetch/_002_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(trace_pc_1));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_262_  (.D(\u_core/u_fetch/_001_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(trace_pc_2));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_263_  (.D(\u_core/u_fetch/_000_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(trace_pc_3));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_264_  (.D(\u_core/u_fetch/_033_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(trace_pc_4));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_265_  (.D(\u_core/u_fetch/_032_ ),
    .CLK(clknet_leaf_23_clk_regs),
    .Q(trace_pc_5));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_266_  (.D(\u_core/u_fetch/_031_ ),
    .CLK(clknet_leaf_21_clk_regs),
    .Q(trace_pc_6));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_267_  (.D(\u_core/u_fetch/_030_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(trace_pc_7));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_268_  (.D(\u_core/u_fetch/_013_ ),
    .CLK(clknet_leaf_22_clk_regs),
    .Q(trace_pc_8));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_269_  (.D(\u_core/u_fetch/_016_ ),
    .CLK(clknet_leaf_14_clk_regs),
    .Q(\u_core/instr_valid ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_270_  (.D(\u_core/u_fetch/_028_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_fetch/byte_lane [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_271_  (.D(\u_core/u_fetch/_019_ ),
    .CLK(clknet_leaf_6_clk_regs),
    .Q(\u_core/u_fetch/byte_lane [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_272_  (.D(\u_core/u_fetch/_024_ ),
    .CLK(clknet_leaf_8_clk_regs),
    .Q(\u_core/u_fetch/nvm_then ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_273_  (.D(\u_core/u_fetch/_020_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_fetch/nvm_byte [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_274_  (.D(\u_core/u_fetch/_006_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_fetch/nvm_byte [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_275_  (.D(\u_core/u_fetch/_005_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_fetch/nvm_byte [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_276_  (.D(\u_core/u_fetch/_004_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_fetch/nvm_byte [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_277_  (.D(\u_core/u_fetch/_029_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_fetch/nvm_byte [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_278_  (.D(\u_core/u_fetch/_023_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_fetch/nvm_byte [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_279_  (.D(\u_core/u_fetch/_022_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_fetch/nvm_byte [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_fetch/_280_  (.D(\u_core/u_fetch/_027_ ),
    .CLK(clknet_leaf_7_clk_regs),
    .Q(\u_core/u_fetch/nvm_byte [7]));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_fetch/place100  (.I(\u_core/byte_req ),
    .Z(\u_core/u_fetch/net100 ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_363_  (.I0(\u_core/u_regs/regs[0] [0]),
    .I1(\u_core/u_regs/regs[4] [0]),
    .I2(\u_core/u_regs/regs[1] [0]),
    .I3(\u_core/u_regs/regs[5] [0]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/u_regs/_130_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_365_  (.I0(\u_core/u_regs/regs[2] [0]),
    .I1(\u_core/u_regs/regs[6] [0]),
    .I2(\u_core/u_regs/regs[3] [0]),
    .I3(\u_core/u_regs/regs[7] [0]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/u_regs/_132_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_366_  (.I0(\u_core/u_regs/regs[8] [0]),
    .I1(\u_core/u_regs/regs[12] [0]),
    .I2(\u_core/u_regs/regs[9] [0]),
    .I3(\u_core/u_regs/regs[13] [0]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/u_regs/_133_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_368_  (.I0(\u_core/u_regs/regs[10] [0]),
    .I1(\u_core/z [0]),
    .I2(\u_core/u_regs/regs[11] [0]),
    .I3(\u_core/z [8]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/u_regs/_135_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_371_  (.I0(\u_core/u_regs/_130_ ),
    .I1(\u_core/u_regs/_132_ ),
    .I2(\u_core/u_regs/_133_ ),
    .I3(\u_core/u_regs/_135_ ),
    .S0(\u_core/net185 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/rr [0]));
 gf180mcu_fd_sc_mcu9t5v0__inv_1 \u_core/u_regs/_372_  (.I(\u_core/net187 ),
    .ZN(\u_core/u_regs/_138_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_374_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/u_regs/regs[15] [6]),
    .ZN(\u_core/u_regs/_140_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_regs/_375_  (.A1(\u_core/net186 ),
    .A2(\u_core/net187 ),
    .Z(\u_core/u_regs/_141_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_regs/_378_  (.A1(\u_core/net186 ),
    .A2(\u_core/u_regs/_138_ ),
    .ZN(\u_core/u_regs/_144_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_380_  (.A1(\u_core/u_regs/regs[11] [6]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/_144_ ),
    .B2(\u_core/u_regs/regs[13] [6]),
    .ZN(\u_core/u_regs/_146_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_381_  (.A1(\u_core/u_regs/_140_ ),
    .A2(\u_core/u_regs/_146_ ),
    .ZN(\u_core/pointer [14]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_382_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/u_regs/regs[15] [5]),
    .ZN(\u_core/u_regs/_147_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_383_  (.A1(\u_core/u_regs/regs[11] [5]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/_144_ ),
    .B2(\u_core/u_regs/regs[13] [5]),
    .ZN(\u_core/u_regs/_148_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_384_  (.A1(\u_core/u_regs/_147_ ),
    .A2(\u_core/u_regs/_148_ ),
    .ZN(\u_core/pointer [13]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_385_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/u_regs/regs[15] [4]),
    .ZN(\u_core/u_regs/_149_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_386_  (.A1(\u_core/u_regs/regs[11] [4]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/_144_ ),
    .B2(\u_core/u_regs/regs[13] [4]),
    .ZN(\u_core/u_regs/_150_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_387_  (.A1(\u_core/u_regs/_149_ ),
    .A2(\u_core/u_regs/_150_ ),
    .ZN(\u_core/pointer [12]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_388_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/u_regs/regs[15] [3]),
    .ZN(\u_core/u_regs/_151_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_389_  (.A1(\u_core/u_regs/regs[11] [3]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/_144_ ),
    .B2(\u_core/u_regs/regs[13] [3]),
    .ZN(\u_core/u_regs/_152_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_390_  (.A1(\u_core/u_regs/_151_ ),
    .A2(\u_core/u_regs/_152_ ),
    .ZN(\u_core/pointer [11]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_391_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/u_regs/regs[15] [2]),
    .ZN(\u_core/u_regs/_153_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_392_  (.A1(\u_core/u_regs/regs[11] [2]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/net181 ),
    .B2(\u_core/u_regs/regs[13] [2]),
    .ZN(\u_core/u_regs/_154_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_393_  (.A1(\u_core/u_regs/_153_ ),
    .A2(\u_core/u_regs/_154_ ),
    .ZN(\u_core/pointer [10]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_394_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/u_regs/regs[15] [1]),
    .ZN(\u_core/u_regs/_155_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_395_  (.A1(\u_core/u_regs/regs[11] [1]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/net181 ),
    .B2(\u_core/u_regs/regs[13] [1]),
    .ZN(\u_core/u_regs/_156_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_396_  (.A1(\u_core/u_regs/_155_ ),
    .A2(\u_core/u_regs/_156_ ),
    .ZN(\u_core/pointer [9]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_397_  (.A1(\u_core/z [8]),
    .A2(\u_core/u_regs/_138_ ),
    .ZN(\u_core/u_regs/_157_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_398_  (.A1(\u_core/u_regs/regs[11] [0]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/net181 ),
    .B2(\u_core/u_regs/regs[13] [0]),
    .ZN(\u_core/u_regs/_158_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_399_  (.A1(\u_core/u_regs/_157_ ),
    .A2(\u_core/u_regs/_158_ ),
    .ZN(\u_core/pointer [8]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_400_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/z [7]),
    .ZN(\u_core/u_regs/_159_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_401_  (.A1(\u_core/u_regs/regs[10] [7]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/net181 ),
    .B2(\u_core/u_regs/regs[12] [7]),
    .ZN(\u_core/u_regs/_160_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_402_  (.A1(\u_core/u_regs/_159_ ),
    .A2(\u_core/u_regs/_160_ ),
    .ZN(\u_core/pointer [7]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_403_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/z [6]),
    .ZN(\u_core/u_regs/_161_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_404_  (.A1(\u_core/u_regs/regs[10] [6]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/_144_ ),
    .B2(\u_core/u_regs/regs[12] [6]),
    .ZN(\u_core/u_regs/_162_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_405_  (.A1(\u_core/u_regs/_161_ ),
    .A2(\u_core/u_regs/_162_ ),
    .ZN(\u_core/pointer [6]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_406_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/z [5]),
    .ZN(\u_core/u_regs/_163_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_407_  (.A1(\u_core/u_regs/regs[10] [5]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/_144_ ),
    .B2(\u_core/u_regs/regs[12] [5]),
    .ZN(\u_core/u_regs/_164_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_408_  (.A1(\u_core/u_regs/_163_ ),
    .A2(\u_core/u_regs/_164_ ),
    .ZN(\u_core/pointer [5]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_409_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/z [4]),
    .ZN(\u_core/u_regs/_165_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_410_  (.A1(\u_core/u_regs/regs[10] [4]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/_144_ ),
    .B2(\u_core/u_regs/regs[12] [4]),
    .ZN(\u_core/u_regs/_166_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_411_  (.A1(\u_core/u_regs/_165_ ),
    .A2(\u_core/u_regs/_166_ ),
    .ZN(\u_core/pointer [4]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_412_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/z [3]),
    .ZN(\u_core/u_regs/_167_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_413_  (.A1(\u_core/u_regs/regs[10] [3]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/_144_ ),
    .B2(\u_core/u_regs/regs[12] [3]),
    .ZN(\u_core/u_regs/_168_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_414_  (.A1(\u_core/u_regs/_167_ ),
    .A2(\u_core/u_regs/_168_ ),
    .ZN(\u_core/pointer [3]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_415_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/z [2]),
    .ZN(\u_core/u_regs/_169_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_416_  (.A1(\u_core/u_regs/regs[10] [2]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/net181 ),
    .B2(\u_core/u_regs/regs[12] [2]),
    .ZN(\u_core/u_regs/_170_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_417_  (.A1(\u_core/u_regs/_169_ ),
    .A2(\u_core/u_regs/_170_ ),
    .ZN(\u_core/pointer [2]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_418_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/z [1]),
    .ZN(\u_core/u_regs/_171_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_419_  (.A1(\u_core/u_regs/regs[10] [1]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/net181 ),
    .B2(\u_core/u_regs/regs[12] [1]),
    .ZN(\u_core/u_regs/_172_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_420_  (.A1(\u_core/u_regs/_171_ ),
    .A2(\u_core/u_regs/_172_ ),
    .ZN(\u_core/pointer [1]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_421_  (.A1(\u_core/z [0]),
    .A2(\u_core/u_regs/_138_ ),
    .ZN(\u_core/u_regs/_173_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_422_  (.A1(\u_core/u_regs/regs[10] [0]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/net181 ),
    .B2(\u_core/u_regs/regs[12] [0]),
    .ZN(\u_core/u_regs/_174_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_423_  (.A1(\u_core/u_regs/_173_ ),
    .A2(\u_core/u_regs/_174_ ),
    .ZN(\u_core/pointer [0]));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_regs/_424_  (.A1(\u_core/load_num [3]),
    .A2(\u_core/load_num [2]),
    .Z(\u_core/u_regs/_175_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_428_  (.I0(\u_core/u_regs/regs[12] [6]),
    .I1(\u_core/z [6]),
    .I2(\u_core/u_regs/regs[13] [6]),
    .I3(\u_core/u_regs/regs[15] [6]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_179_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_regs/_429_  (.I(\u_core/load_num [3]),
    .ZN(\u_core/u_regs/_180_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_regs/_430_  (.A1(\u_core/u_regs/_180_ ),
    .A2(\u_core/load_num [2]),
    .ZN(\u_core/u_regs/_181_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_433_  (.I0(\u_core/u_regs/regs[8] [6]),
    .I1(\u_core/u_regs/regs[9] [6]),
    .I2(\u_core/u_regs/regs[10] [6]),
    .I3(\u_core/u_regs/regs[11] [6]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_184_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_434_  (.A1(\u_core/u_regs/_175_ ),
    .A2(\u_core/u_regs/_179_ ),
    .B1(\u_core/u_regs/_181_ ),
    .B2(\u_core/u_regs/_184_ ),
    .ZN(\u_core/u_regs/_185_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_regs/_435_  (.A1(\u_core/load_num [3]),
    .A2(\u_core/load_num [2]),
    .ZN(\u_core/u_regs/_186_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_439_  (.I0(\u_core/u_regs/regs[0] [6]),
    .I1(\u_core/u_regs/regs[1] [6]),
    .I2(\u_core/u_regs/regs[2] [6]),
    .I3(\u_core/u_regs/regs[3] [6]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_190_ ));
 gf180mcu_fd_sc_mcu9t5v0__and2_1 \u_core/u_regs/_440_  (.A1(\u_core/u_regs/_180_ ),
    .A2(\u_core/load_num [2]),
    .Z(\u_core/u_regs/_191_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_442_  (.I0(\u_core/u_regs/regs[4] [6]),
    .I1(\u_core/u_regs/regs[6] [6]),
    .I2(\u_core/u_regs/regs[5] [6]),
    .I3(\u_core/u_regs/regs[7] [6]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_193_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_443_  (.A1(\u_core/u_regs/_186_ ),
    .A2(\u_core/u_regs/_190_ ),
    .B1(\u_core/u_regs/_191_ ),
    .B2(\u_core/u_regs/_193_ ),
    .ZN(\u_core/u_regs/_194_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_444_  (.A1(\u_core/u_regs/_185_ ),
    .A2(\u_core/u_regs/_194_ ),
    .ZN(\u_core/rd [6]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_445_  (.I0(\u_core/u_regs/regs[12] [5]),
    .I1(\u_core/z [5]),
    .I2(\u_core/u_regs/regs[13] [5]),
    .I3(\u_core/u_regs/regs[15] [5]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_195_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_446_  (.I0(\u_core/u_regs/regs[4] [5]),
    .I1(\u_core/u_regs/regs[6] [5]),
    .I2(\u_core/u_regs/regs[5] [5]),
    .I3(\u_core/u_regs/regs[7] [5]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_196_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_447_  (.A1(\u_core/u_regs/_175_ ),
    .A2(\u_core/u_regs/_195_ ),
    .B1(\u_core/u_regs/_196_ ),
    .B2(\u_core/u_regs/_191_ ),
    .ZN(\u_core/u_regs/_197_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_448_  (.I0(\u_core/u_regs/regs[8] [5]),
    .I1(\u_core/u_regs/regs[9] [5]),
    .I2(\u_core/u_regs/regs[10] [5]),
    .I3(\u_core/u_regs/regs[11] [5]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_198_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_450_  (.I0(\u_core/u_regs/regs[0] [5]),
    .I1(\u_core/u_regs/regs[1] [5]),
    .I2(\u_core/u_regs/regs[2] [5]),
    .I3(\u_core/u_regs/regs[3] [5]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_200_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_451_  (.A1(\u_core/u_regs/_181_ ),
    .A2(\u_core/u_regs/_198_ ),
    .B1(\u_core/u_regs/_200_ ),
    .B2(\u_core/u_regs/_186_ ),
    .ZN(\u_core/u_regs/_201_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_452_  (.A1(\u_core/u_regs/_197_ ),
    .A2(\u_core/u_regs/_201_ ),
    .ZN(\u_core/rd [5]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_453_  (.I0(\u_core/u_regs/regs[8] [4]),
    .I1(\u_core/u_regs/regs[9] [4]),
    .I2(\u_core/u_regs/regs[10] [4]),
    .I3(\u_core/u_regs/regs[11] [4]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_202_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_454_  (.I0(\u_core/u_regs/regs[4] [4]),
    .I1(\u_core/u_regs/regs[6] [4]),
    .I2(\u_core/u_regs/regs[5] [4]),
    .I3(\u_core/u_regs/regs[7] [4]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_203_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_455_  (.A1(\u_core/u_regs/_181_ ),
    .A2(\u_core/u_regs/_202_ ),
    .B1(\u_core/u_regs/_203_ ),
    .B2(\u_core/u_regs/_191_ ),
    .ZN(\u_core/u_regs/_204_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_456_  (.I0(\u_core/u_regs/regs[0] [4]),
    .I1(\u_core/u_regs/regs[1] [4]),
    .I2(\u_core/u_regs/regs[2] [4]),
    .I3(\u_core/u_regs/regs[3] [4]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_205_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_457_  (.I0(\u_core/u_regs/regs[12] [4]),
    .I1(\u_core/z [4]),
    .I2(\u_core/u_regs/regs[13] [4]),
    .I3(\u_core/u_regs/regs[15] [4]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_206_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_458_  (.A1(\u_core/u_regs/_186_ ),
    .A2(\u_core/u_regs/_205_ ),
    .B1(\u_core/u_regs/_206_ ),
    .B2(\u_core/u_regs/_175_ ),
    .ZN(\u_core/u_regs/_207_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_459_  (.A1(\u_core/u_regs/_204_ ),
    .A2(\u_core/u_regs/_207_ ),
    .ZN(\u_core/rd [4]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_460_  (.I0(\u_core/u_regs/regs[0] [3]),
    .I1(\u_core/u_regs/regs[1] [3]),
    .I2(\u_core/u_regs/regs[2] [3]),
    .I3(\u_core/u_regs/regs[3] [3]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_208_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_461_  (.I0(\u_core/u_regs/regs[4] [3]),
    .I1(\u_core/u_regs/regs[6] [3]),
    .I2(\u_core/u_regs/regs[5] [3]),
    .I3(\u_core/u_regs/regs[7] [3]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_209_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_462_  (.A1(\u_core/u_regs/_186_ ),
    .A2(\u_core/u_regs/_208_ ),
    .B1(\u_core/u_regs/_209_ ),
    .B2(\u_core/u_regs/_191_ ),
    .ZN(\u_core/u_regs/_210_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_463_  (.I0(\u_core/u_regs/regs[8] [3]),
    .I1(\u_core/u_regs/regs[9] [3]),
    .I2(\u_core/u_regs/regs[10] [3]),
    .I3(\u_core/u_regs/regs[11] [3]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_211_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_464_  (.I0(\u_core/u_regs/regs[12] [3]),
    .I1(\u_core/z [3]),
    .I2(\u_core/u_regs/regs[13] [3]),
    .I3(\u_core/u_regs/regs[15] [3]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_212_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_465_  (.A1(\u_core/u_regs/_181_ ),
    .A2(\u_core/u_regs/_211_ ),
    .B1(\u_core/u_regs/_212_ ),
    .B2(\u_core/u_regs/_175_ ),
    .ZN(\u_core/u_regs/_213_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_466_  (.A1(\u_core/u_regs/_210_ ),
    .A2(\u_core/u_regs/_213_ ),
    .ZN(\u_core/rd [3]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_467_  (.I0(\u_core/u_regs/regs[12] [2]),
    .I1(\u_core/z [2]),
    .I2(\u_core/u_regs/regs[13] [2]),
    .I3(\u_core/u_regs/regs[15] [2]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_214_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_468_  (.I0(\u_core/u_regs/regs[0] [2]),
    .I1(\u_core/u_regs/regs[1] [2]),
    .I2(\u_core/u_regs/regs[2] [2]),
    .I3(\u_core/u_regs/regs[3] [2]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_215_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_469_  (.A1(\u_core/u_regs/_175_ ),
    .A2(\u_core/u_regs/_214_ ),
    .B1(\u_core/u_regs/_215_ ),
    .B2(\u_core/u_regs/_186_ ),
    .ZN(\u_core/u_regs/_216_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_470_  (.I0(\u_core/u_regs/regs[4] [2]),
    .I1(\u_core/u_regs/regs[6] [2]),
    .I2(\u_core/u_regs/regs[5] [2]),
    .I3(\u_core/u_regs/regs[7] [2]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_217_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_471_  (.I0(\u_core/u_regs/regs[8] [2]),
    .I1(\u_core/u_regs/regs[9] [2]),
    .I2(\u_core/u_regs/regs[10] [2]),
    .I3(\u_core/u_regs/regs[11] [2]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_218_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_472_  (.A1(\u_core/u_regs/_191_ ),
    .A2(\u_core/u_regs/_217_ ),
    .B1(\u_core/u_regs/_218_ ),
    .B2(\u_core/u_regs/_181_ ),
    .ZN(\u_core/u_regs/_219_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_473_  (.A1(\u_core/u_regs/_216_ ),
    .A2(\u_core/u_regs/_219_ ),
    .ZN(\u_core/rd [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_474_  (.I0(\u_core/u_regs/regs[12] [1]),
    .I1(\u_core/z [1]),
    .I2(\u_core/u_regs/regs[13] [1]),
    .I3(\u_core/u_regs/regs[15] [1]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_220_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_475_  (.I0(\u_core/u_regs/regs[8] [1]),
    .I1(\u_core/u_regs/regs[9] [1]),
    .I2(\u_core/u_regs/regs[10] [1]),
    .I3(\u_core/u_regs/regs[11] [1]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_221_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_476_  (.A1(\u_core/u_regs/_175_ ),
    .A2(\u_core/u_regs/_220_ ),
    .B1(\u_core/u_regs/_221_ ),
    .B2(\u_core/u_regs/_181_ ),
    .ZN(\u_core/u_regs/_222_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_477_  (.I0(\u_core/u_regs/regs[4] [1]),
    .I1(\u_core/u_regs/regs[6] [1]),
    .I2(\u_core/u_regs/regs[5] [1]),
    .I3(\u_core/u_regs/regs[7] [1]),
    .S0(\u_core/u_regs/net183 ),
    .S1(\u_core/u_regs/net182 ),
    .Z(\u_core/u_regs/_223_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_478_  (.I0(\u_core/u_regs/regs[0] [1]),
    .I1(\u_core/u_regs/regs[1] [1]),
    .I2(\u_core/u_regs/regs[2] [1]),
    .I3(\u_core/u_regs/regs[3] [1]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_224_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_479_  (.A1(\u_core/u_regs/_191_ ),
    .A2(\u_core/u_regs/_223_ ),
    .B1(\u_core/u_regs/_224_ ),
    .B2(\u_core/u_regs/_186_ ),
    .ZN(\u_core/u_regs/_225_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_480_  (.A1(\u_core/u_regs/_222_ ),
    .A2(\u_core/u_regs/_225_ ),
    .ZN(\u_core/rd [1]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_481_  (.I0(\u_core/u_regs/regs[4] [0]),
    .I1(\u_core/u_regs/regs[5] [0]),
    .I2(\u_core/u_regs/regs[6] [0]),
    .I3(\u_core/u_regs/regs[7] [0]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_226_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_482_  (.I0(\u_core/u_regs/regs[0] [0]),
    .I1(\u_core/u_regs/regs[1] [0]),
    .I2(\u_core/u_regs/regs[2] [0]),
    .I3(\u_core/u_regs/regs[3] [0]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_227_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_483_  (.A1(\u_core/u_regs/_191_ ),
    .A2(\u_core/u_regs/_226_ ),
    .B1(\u_core/u_regs/_227_ ),
    .B2(\u_core/u_regs/_186_ ),
    .ZN(\u_core/u_regs/_228_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_484_  (.I0(\u_core/u_regs/regs[12] [0]),
    .I1(\u_core/u_regs/regs[13] [0]),
    .I2(\u_core/z [0]),
    .I3(\u_core/z [8]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_229_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_485_  (.I0(\u_core/u_regs/regs[8] [0]),
    .I1(\u_core/u_regs/regs[9] [0]),
    .I2(\u_core/u_regs/regs[10] [0]),
    .I3(\u_core/u_regs/regs[11] [0]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_230_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_486_  (.A1(\u_core/u_regs/_175_ ),
    .A2(\u_core/u_regs/_229_ ),
    .B1(\u_core/u_regs/_230_ ),
    .B2(\u_core/u_regs/_181_ ),
    .ZN(\u_core/u_regs/_231_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_487_  (.A1(\u_core/u_regs/_228_ ),
    .A2(\u_core/u_regs/_231_ ),
    .ZN(\u_core/rd [0]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_488_  (.I0(\u_core/u_regs/regs[0] [6]),
    .I1(\u_core/u_regs/regs[4] [6]),
    .I2(\u_core/u_regs/regs[8] [6]),
    .I3(\u_core/u_regs/regs[12] [6]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_232_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_489_  (.I0(\u_core/u_regs/regs[2] [6]),
    .I1(\u_core/u_regs/regs[6] [6]),
    .I2(\u_core/u_regs/regs[10] [6]),
    .I3(\u_core/z [6]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_233_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_490_  (.I0(\u_core/u_regs/regs[1] [6]),
    .I1(\u_core/u_regs/regs[5] [6]),
    .I2(\u_core/u_regs/regs[9] [6]),
    .I3(\u_core/u_regs/regs[13] [6]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_234_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_491_  (.I0(\u_core/u_regs/regs[3] [6]),
    .I1(\u_core/u_regs/regs[7] [6]),
    .I2(\u_core/u_regs/regs[11] [6]),
    .I3(\u_core/u_regs/regs[15] [6]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_235_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_492_  (.I0(\u_core/u_regs/_232_ ),
    .I1(\u_core/u_regs/_233_ ),
    .I2(\u_core/u_regs/_234_ ),
    .I3(\u_core/u_regs/_235_ ),
    .S0(\u_core/net185 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/rr [6]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_493_  (.I0(\u_core/u_regs/regs[0] [2]),
    .I1(\u_core/u_regs/regs[8] [2]),
    .I2(\u_core/u_regs/regs[4] [2]),
    .I3(\u_core/u_regs/regs[12] [2]),
    .S0(\u_core/net187 ),
    .S1(\u_core/net186 ),
    .Z(\u_core/u_regs/_236_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_494_  (.I0(\u_core/u_regs/regs[2] [2]),
    .I1(\u_core/u_regs/regs[6] [2]),
    .I2(\u_core/u_regs/regs[10] [2]),
    .I3(\u_core/z [2]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_237_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_495_  (.I0(\u_core/u_regs/regs[1] [2]),
    .I1(\u_core/u_regs/regs[9] [2]),
    .I2(\u_core/u_regs/regs[5] [2]),
    .I3(\u_core/u_regs/regs[13] [2]),
    .S0(\u_core/net187 ),
    .S1(\u_core/net186 ),
    .Z(\u_core/u_regs/_238_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_496_  (.I0(\u_core/u_regs/regs[3] [2]),
    .I1(\u_core/u_regs/regs[7] [2]),
    .I2(\u_core/u_regs/regs[11] [2]),
    .I3(\u_core/u_regs/regs[15] [2]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_239_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_497_  (.I0(\u_core/u_regs/_236_ ),
    .I1(\u_core/u_regs/_237_ ),
    .I2(\u_core/u_regs/_238_ ),
    .I3(\u_core/u_regs/_239_ ),
    .S0(\u_core/net185 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/rr [2]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_498_  (.I0(\u_core/u_regs/regs[0] [4]),
    .I1(\u_core/u_regs/regs[2] [4]),
    .I2(\u_core/u_regs/regs[4] [4]),
    .I3(\u_core/u_regs/regs[6] [4]),
    .S0(\u_core/net185 ),
    .S1(\u_core/net186 ),
    .Z(\u_core/u_regs/_240_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_499_  (.I0(\u_core/u_regs/regs[8] [4]),
    .I1(\u_core/u_regs/regs[12] [4]),
    .I2(\u_core/u_regs/regs[10] [4]),
    .I3(\u_core/z [4]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net185 ),
    .Z(\u_core/u_regs/_241_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_500_  (.I0(\u_core/u_regs/regs[1] [4]),
    .I1(\u_core/u_regs/regs[3] [4]),
    .I2(\u_core/u_regs/regs[5] [4]),
    .I3(\u_core/u_regs/regs[7] [4]),
    .S0(\u_core/net185 ),
    .S1(\u_core/net186 ),
    .Z(\u_core/u_regs/_242_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_501_  (.I0(\u_core/u_regs/regs[9] [4]),
    .I1(\u_core/u_regs/regs[13] [4]),
    .I2(\u_core/u_regs/regs[11] [4]),
    .I3(\u_core/u_regs/regs[15] [4]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net185 ),
    .Z(\u_core/u_regs/_243_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_502_  (.I0(\u_core/u_regs/_240_ ),
    .I1(\u_core/u_regs/_241_ ),
    .I2(\u_core/u_regs/_242_ ),
    .I3(\u_core/u_regs/_243_ ),
    .S0(\u_core/net187 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/rr [4]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_503_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/u_regs/regs[15] [7]),
    .ZN(\u_core/u_regs/_244_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_504_  (.A1(\u_core/u_regs/regs[11] [7]),
    .A2(\u_core/u_regs/_141_ ),
    .B1(\u_core/u_regs/net181 ),
    .B2(\u_core/u_regs/regs[13] [7]),
    .ZN(\u_core/u_regs/_245_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_505_  (.A1(\u_core/u_regs/_244_ ),
    .A2(\u_core/u_regs/_245_ ),
    .ZN(\u_core/pointer [15]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_506_  (.I0(\u_core/u_regs/regs[0] [7]),
    .I1(\u_core/u_regs/regs[4] [7]),
    .I2(\u_core/u_regs/regs[2] [7]),
    .I3(\u_core/u_regs/regs[6] [7]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net185 ),
    .Z(\u_core/u_regs/_246_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_507_  (.I0(\u_core/u_regs/regs[8] [7]),
    .I1(\u_core/u_regs/regs[12] [7]),
    .I2(\u_core/u_regs/regs[10] [7]),
    .I3(\u_core/z [7]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net185 ),
    .Z(\u_core/u_regs/_247_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_508_  (.I0(\u_core/u_regs/regs[1] [7]),
    .I1(\u_core/u_regs/regs[5] [7]),
    .I2(\u_core/u_regs/regs[3] [7]),
    .I3(\u_core/u_regs/regs[7] [7]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net185 ),
    .Z(\u_core/u_regs/_248_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_509_  (.I0(\u_core/u_regs/regs[9] [7]),
    .I1(\u_core/u_regs/regs[13] [7]),
    .I2(\u_core/u_regs/regs[11] [7]),
    .I3(\u_core/u_regs/regs[15] [7]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net185 ),
    .Z(\u_core/u_regs/_249_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_510_  (.I0(\u_core/u_regs/_246_ ),
    .I1(\u_core/u_regs/_247_ ),
    .I2(\u_core/u_regs/_248_ ),
    .I3(\u_core/u_regs/_249_ ),
    .S0(\u_core/net187 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/rr [7]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_511_  (.I0(\u_core/u_regs/regs[12] [7]),
    .I1(\u_core/u_regs/regs[13] [7]),
    .I2(\u_core/z [7]),
    .I3(\u_core/u_regs/regs[15] [7]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_250_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_512_  (.I0(\u_core/u_regs/regs[0] [7]),
    .I1(\u_core/u_regs/regs[1] [7]),
    .I2(\u_core/u_regs/regs[2] [7]),
    .I3(\u_core/u_regs/regs[3] [7]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_251_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_513_  (.A1(\u_core/u_regs/_175_ ),
    .A2(\u_core/u_regs/_250_ ),
    .B1(\u_core/u_regs/_251_ ),
    .B2(\u_core/u_regs/_186_ ),
    .ZN(\u_core/u_regs/_252_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_514_  (.I0(\u_core/u_regs/regs[4] [7]),
    .I1(\u_core/u_regs/regs[5] [7]),
    .I2(\u_core/u_regs/regs[6] [7]),
    .I3(\u_core/u_regs/regs[7] [7]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_253_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_515_  (.I0(\u_core/u_regs/regs[8] [7]),
    .I1(\u_core/u_regs/regs[9] [7]),
    .I2(\u_core/u_regs/regs[10] [7]),
    .I3(\u_core/u_regs/regs[11] [7]),
    .S0(\u_core/u_regs/net182 ),
    .S1(\u_core/u_regs/net183 ),
    .Z(\u_core/u_regs/_254_ ));
 gf180mcu_fd_sc_mcu9t5v0__aoi22_1 \u_core/u_regs/_516_  (.A1(\u_core/u_regs/_191_ ),
    .A2(\u_core/u_regs/_253_ ),
    .B1(\u_core/u_regs/_254_ ),
    .B2(\u_core/u_regs/_181_ ),
    .ZN(\u_core/u_regs/_255_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_517_  (.A1(\u_core/u_regs/_252_ ),
    .A2(\u_core/u_regs/_255_ ),
    .ZN(\u_core/rd [7]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_518_  (.I0(\u_core/u_regs/regs[0] [5]),
    .I1(\u_core/u_regs/regs[4] [5]),
    .I2(\u_core/u_regs/regs[8] [5]),
    .I3(\u_core/u_regs/regs[12] [5]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_256_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_519_  (.I0(\u_core/u_regs/regs[2] [5]),
    .I1(\u_core/u_regs/regs[6] [5]),
    .I2(\u_core/u_regs/regs[10] [5]),
    .I3(\u_core/z [5]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_257_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_520_  (.I0(\u_core/u_regs/regs[1] [5]),
    .I1(\u_core/u_regs/regs[5] [5]),
    .I2(\u_core/u_regs/regs[9] [5]),
    .I3(\u_core/u_regs/regs[13] [5]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_258_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_521_  (.I0(\u_core/u_regs/regs[3] [5]),
    .I1(\u_core/u_regs/regs[7] [5]),
    .I2(\u_core/u_regs/regs[11] [5]),
    .I3(\u_core/u_regs/regs[15] [5]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net187 ),
    .Z(\u_core/u_regs/_259_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_522_  (.I0(\u_core/u_regs/_256_ ),
    .I1(\u_core/u_regs/_257_ ),
    .I2(\u_core/u_regs/_258_ ),
    .I3(\u_core/u_regs/_259_ ),
    .S0(\u_core/net185 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/rr [5]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_523_  (.I0(\u_core/u_regs/regs[0] [1]),
    .I1(\u_core/u_regs/regs[1] [1]),
    .I2(\u_core/u_regs/regs[4] [1]),
    .I3(\u_core/u_regs/regs[5] [1]),
    .S0(\u_core/net184 ),
    .S1(\u_core/net186 ),
    .Z(\u_core/u_regs/_260_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_524_  (.I0(\u_core/u_regs/regs[8] [1]),
    .I1(\u_core/u_regs/regs[9] [1]),
    .I2(\u_core/u_regs/regs[12] [1]),
    .I3(\u_core/u_regs/regs[13] [1]),
    .S0(\u_core/net184 ),
    .S1(\u_core/net186 ),
    .Z(\u_core/u_regs/_261_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_525_  (.I0(\u_core/u_regs/_260_ ),
    .I1(\u_core/u_regs/_261_ ),
    .S(\u_core/net187 ),
    .Z(\u_core/u_regs/_262_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_526_  (.I0(\u_core/u_regs/regs[2] [1]),
    .I1(\u_core/u_regs/regs[3] [1]),
    .I2(\u_core/u_regs/regs[6] [1]),
    .I3(\u_core/u_regs/regs[7] [1]),
    .S0(\u_core/net184 ),
    .S1(\u_core/net186 ),
    .Z(\u_core/u_regs/_263_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_527_  (.I0(\u_core/u_regs/regs[10] [1]),
    .I1(\u_core/z [1]),
    .I2(\u_core/u_regs/regs[11] [1]),
    .I3(\u_core/u_regs/regs[15] [1]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/u_regs/_264_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_528_  (.I0(\u_core/u_regs/_263_ ),
    .I1(\u_core/u_regs/_264_ ),
    .S(\u_core/net187 ),
    .Z(\u_core/u_regs/_265_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_529_  (.I0(\u_core/u_regs/_262_ ),
    .I1(\u_core/u_regs/_265_ ),
    .S(\u_core/net185 ),
    .Z(\u_core/rr [1]));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_530_  (.I0(\u_core/u_regs/regs[0] [3]),
    .I1(\u_core/u_regs/regs[4] [3]),
    .I2(\u_core/u_regs/regs[2] [3]),
    .I3(\u_core/u_regs/regs[6] [3]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net185 ),
    .Z(\u_core/u_regs/_266_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_531_  (.I0(\u_core/u_regs/regs[1] [3]),
    .I1(\u_core/u_regs/regs[3] [3]),
    .I2(\u_core/u_regs/regs[5] [3]),
    .I3(\u_core/u_regs/regs[7] [3]),
    .S0(\u_core/net185 ),
    .S1(\u_core/net186 ),
    .Z(\u_core/u_regs/_267_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_532_  (.I0(\u_core/u_regs/_266_ ),
    .I1(\u_core/u_regs/_267_ ),
    .S(\u_core/net184 ),
    .Z(\u_core/u_regs/_268_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_533_  (.I0(\u_core/u_regs/regs[8] [3]),
    .I1(\u_core/u_regs/regs[9] [3]),
    .I2(\u_core/u_regs/regs[12] [3]),
    .I3(\u_core/u_regs/regs[13] [3]),
    .S0(\u_core/net184 ),
    .S1(\u_core/net186 ),
    .Z(\u_core/u_regs/_269_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux4_1 \u_core/u_regs/_534_  (.I0(\u_core/u_regs/regs[10] [3]),
    .I1(\u_core/z [3]),
    .I2(\u_core/u_regs/regs[11] [3]),
    .I3(\u_core/u_regs/regs[15] [3]),
    .S0(\u_core/net186 ),
    .S1(\u_core/net184 ),
    .Z(\u_core/u_regs/_270_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_535_  (.I0(\u_core/u_regs/_269_ ),
    .I1(\u_core/u_regs/_270_ ),
    .S(\u_core/net185 ),
    .Z(\u_core/u_regs/_271_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_536_  (.I0(\u_core/u_regs/_268_ ),
    .I1(\u_core/u_regs/_271_ ),
    .S(\u_core/net187 ),
    .Z(\u_core/rr [3]));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_538_  (.A1(\u_core/u_regs/_138_ ),
    .A2(\u_core/pointer_write ),
    .ZN(\u_core/u_regs/_273_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_540_  (.I0(\u_core/pointer_next [12]),
    .I1(\u_core/u_regs/regs[15] [4]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_275_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_regs/_542_  (.I(\u_core/u_regs/net182 ),
    .ZN(\u_core/u_regs/_277_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_regs/_543_  (.I(\u_core/u_regs/net183 ),
    .ZN(\u_core/u_regs/_278_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_regs/_544_  (.A1(\u_core/u_regs/_277_ ),
    .A2(\u_core/u_regs/_278_ ),
    .ZN(\u_core/u_regs/_279_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_545_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_175_ ),
    .A3(\u_core/u_regs/_279_ ),
    .ZN(\u_core/u_regs/_280_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_546_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/_275_ ),
    .S(\u_core/u_regs/_280_ ),
    .Z(\u_core/u_regs/_000_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_548_  (.I0(\u_core/pointer_next [11]),
    .I1(\u_core/u_regs/regs[15] [3]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_282_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_549_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/_282_ ),
    .S(\u_core/u_regs/_280_ ),
    .Z(\u_core/u_regs/_001_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_551_  (.I0(\u_core/pointer_next [10]),
    .I1(\u_core/u_regs/regs[15] [2]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_284_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_552_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/_284_ ),
    .S(\u_core/u_regs/_280_ ),
    .Z(\u_core/u_regs/_002_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_554_  (.I0(\u_core/pointer_next [9]),
    .I1(\u_core/u_regs/regs[15] [1]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_286_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_555_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/_286_ ),
    .S(\u_core/u_regs/_280_ ),
    .Z(\u_core/u_regs/_003_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_557_  (.I0(\u_core/pointer_next [8]),
    .I1(\u_core/z [8]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_288_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_558_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/_288_ ),
    .S(\u_core/u_regs/_280_ ),
    .Z(\u_core/u_regs/_004_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_regs/_560_  (.A1(\u_core/u_regs/net182 ),
    .A2(\u_core/u_regs/net183 ),
    .ZN(\u_core/u_regs/_290_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_561_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_290_ ),
    .A3(\u_core/u_regs/_186_ ),
    .ZN(\u_core/u_regs/_291_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_562_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/regs[0] [6]),
    .S(\u_core/u_regs/_291_ ),
    .Z(\u_core/u_regs/_005_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_564_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/regs[0] [5]),
    .S(\u_core/u_regs/_291_ ),
    .Z(\u_core/u_regs/_006_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_565_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/regs[0] [4]),
    .S(\u_core/u_regs/_291_ ),
    .Z(\u_core/u_regs/_007_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_566_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/regs[0] [3]),
    .S(\u_core/u_regs/_291_ ),
    .Z(\u_core/u_regs/_008_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_567_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/regs[0] [2]),
    .S(\u_core/u_regs/_291_ ),
    .Z(\u_core/u_regs/_009_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_568_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/regs[0] [1]),
    .S(\u_core/u_regs/_291_ ),
    .Z(\u_core/u_regs/_010_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_569_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/regs[0] [0]),
    .S(\u_core/u_regs/_291_ ),
    .Z(\u_core/u_regs/_011_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_regs/_570_  (.A1(\u_core/u_regs/_277_ ),
    .A2(\u_core/u_regs/net183 ),
    .ZN(\u_core/u_regs/_293_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_571_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_293_ ),
    .A3(\u_core/u_regs/_186_ ),
    .ZN(\u_core/u_regs/_294_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_572_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/regs[1] [6]),
    .S(\u_core/u_regs/_294_ ),
    .Z(\u_core/u_regs/_012_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_573_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/regs[1] [5]),
    .S(\u_core/u_regs/_294_ ),
    .Z(\u_core/u_regs/_013_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_574_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/regs[1] [4]),
    .S(\u_core/u_regs/_294_ ),
    .Z(\u_core/u_regs/_014_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_575_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/regs[1] [3]),
    .S(\u_core/u_regs/_294_ ),
    .Z(\u_core/u_regs/_015_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_576_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/regs[1] [2]),
    .S(\u_core/u_regs/_294_ ),
    .Z(\u_core/u_regs/_016_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_577_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/regs[1] [1]),
    .S(\u_core/u_regs/_294_ ),
    .Z(\u_core/u_regs/_017_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_578_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/regs[1] [0]),
    .S(\u_core/u_regs/_294_ ),
    .Z(\u_core/u_regs/_018_ ));
 gf180mcu_fd_sc_mcu9t5v0__nor2_1 \u_core/u_regs/_579_  (.A1(\u_core/u_regs/net182 ),
    .A2(\u_core/u_regs/_278_ ),
    .ZN(\u_core/u_regs/_295_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_580_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_295_ ),
    .A3(\u_core/u_regs/_186_ ),
    .ZN(\u_core/u_regs/_296_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_581_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/regs[2] [6]),
    .S(\u_core/u_regs/_296_ ),
    .Z(\u_core/u_regs/_019_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_582_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/regs[2] [5]),
    .S(\u_core/u_regs/_296_ ),
    .Z(\u_core/u_regs/_020_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_583_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/regs[2] [4]),
    .S(\u_core/u_regs/_296_ ),
    .Z(\u_core/u_regs/_021_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_584_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/regs[2] [3]),
    .S(\u_core/u_regs/_296_ ),
    .Z(\u_core/u_regs/_022_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_585_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/regs[2] [2]),
    .S(\u_core/u_regs/_296_ ),
    .Z(\u_core/u_regs/_023_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_586_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/regs[2] [1]),
    .S(\u_core/u_regs/_296_ ),
    .Z(\u_core/u_regs/_024_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_587_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/regs[2] [0]),
    .S(\u_core/u_regs/_296_ ),
    .Z(\u_core/u_regs/_025_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_588_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_279_ ),
    .A3(\u_core/u_regs/_186_ ),
    .ZN(\u_core/u_regs/_297_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_589_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/regs[3] [6]),
    .S(\u_core/u_regs/_297_ ),
    .Z(\u_core/u_regs/_026_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_590_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/regs[3] [5]),
    .S(\u_core/u_regs/_297_ ),
    .Z(\u_core/u_regs/_027_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_591_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/regs[3] [4]),
    .S(\u_core/u_regs/_297_ ),
    .Z(\u_core/u_regs/_028_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_592_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/regs[3] [3]),
    .S(\u_core/u_regs/_297_ ),
    .Z(\u_core/u_regs/_029_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_593_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/regs[3] [2]),
    .S(\u_core/u_regs/_297_ ),
    .Z(\u_core/u_regs/_030_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_594_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/regs[3] [1]),
    .S(\u_core/u_regs/_297_ ),
    .Z(\u_core/u_regs/_031_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_595_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/regs[3] [0]),
    .S(\u_core/u_regs/_297_ ),
    .Z(\u_core/u_regs/_032_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_596_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_290_ ),
    .A3(\u_core/u_regs/_191_ ),
    .ZN(\u_core/u_regs/_298_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_597_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/regs[4] [6]),
    .S(\u_core/u_regs/_298_ ),
    .Z(\u_core/u_regs/_033_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_598_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/regs[4] [5]),
    .S(\u_core/u_regs/_298_ ),
    .Z(\u_core/u_regs/_034_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_599_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/regs[4] [4]),
    .S(\u_core/u_regs/_298_ ),
    .Z(\u_core/u_regs/_035_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_600_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/regs[4] [3]),
    .S(\u_core/u_regs/_298_ ),
    .Z(\u_core/u_regs/_036_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_601_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/regs[4] [2]),
    .S(\u_core/u_regs/_298_ ),
    .Z(\u_core/u_regs/_037_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_602_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/regs[4] [1]),
    .S(\u_core/u_regs/_298_ ),
    .Z(\u_core/u_regs/_038_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_603_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/regs[4] [0]),
    .S(\u_core/u_regs/_298_ ),
    .Z(\u_core/u_regs/_039_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_regs/_604_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_293_ ),
    .A3(\u_core/u_regs/_191_ ),
    .Z(\u_core/u_regs/_299_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_606_  (.I0(\u_core/u_regs/regs[5] [6]),
    .I1(\u_core/_009_ ),
    .S(\u_core/u_regs/_299_ ),
    .Z(\u_core/u_regs/_040_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_607_  (.I0(\u_core/u_regs/regs[5] [5]),
    .I1(\u_core/_008_ ),
    .S(\u_core/u_regs/_299_ ),
    .Z(\u_core/u_regs/_041_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_608_  (.I0(\u_core/u_regs/regs[5] [4]),
    .I1(\u_core/_007_ ),
    .S(\u_core/u_regs/_299_ ),
    .Z(\u_core/u_regs/_042_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_609_  (.I0(\u_core/u_regs/regs[5] [3]),
    .I1(\u_core/_006_ ),
    .S(\u_core/u_regs/_299_ ),
    .Z(\u_core/u_regs/_043_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_610_  (.I0(\u_core/u_regs/regs[5] [2]),
    .I1(\u_core/_005_ ),
    .S(\u_core/u_regs/_299_ ),
    .Z(\u_core/u_regs/_044_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_611_  (.I0(\u_core/u_regs/regs[5] [1]),
    .I1(\u_core/_004_ ),
    .S(\u_core/u_regs/_299_ ),
    .Z(\u_core/u_regs/_045_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_612_  (.I0(\u_core/u_regs/regs[5] [0]),
    .I1(\u_core/_003_ ),
    .S(\u_core/u_regs/_299_ ),
    .Z(\u_core/u_regs/_046_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_regs/_613_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_295_ ),
    .A3(\u_core/u_regs/_191_ ),
    .Z(\u_core/u_regs/_301_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_615_  (.I0(\u_core/u_regs/regs[6] [6]),
    .I1(\u_core/_009_ ),
    .S(\u_core/u_regs/_301_ ),
    .Z(\u_core/u_regs/_047_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_616_  (.I0(\u_core/u_regs/regs[6] [5]),
    .I1(\u_core/_008_ ),
    .S(\u_core/u_regs/_301_ ),
    .Z(\u_core/u_regs/_048_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_617_  (.I0(\u_core/u_regs/regs[6] [4]),
    .I1(\u_core/_007_ ),
    .S(\u_core/u_regs/_301_ ),
    .Z(\u_core/u_regs/_049_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_618_  (.I0(\u_core/u_regs/regs[6] [3]),
    .I1(\u_core/_006_ ),
    .S(\u_core/u_regs/_301_ ),
    .Z(\u_core/u_regs/_050_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_619_  (.I0(\u_core/u_regs/regs[6] [2]),
    .I1(\u_core/_005_ ),
    .S(\u_core/u_regs/_301_ ),
    .Z(\u_core/u_regs/_051_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_620_  (.I0(\u_core/u_regs/regs[6] [1]),
    .I1(\u_core/_004_ ),
    .S(\u_core/u_regs/_301_ ),
    .Z(\u_core/u_regs/_052_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_621_  (.I0(\u_core/u_regs/regs[6] [0]),
    .I1(\u_core/_003_ ),
    .S(\u_core/u_regs/_301_ ),
    .Z(\u_core/u_regs/_053_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_622_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_279_ ),
    .A3(\u_core/u_regs/_191_ ),
    .ZN(\u_core/u_regs/_303_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_623_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/regs[7] [6]),
    .S(\u_core/u_regs/_303_ ),
    .Z(\u_core/u_regs/_054_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_624_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/regs[7] [5]),
    .S(\u_core/u_regs/_303_ ),
    .Z(\u_core/u_regs/_055_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_625_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/regs[7] [4]),
    .S(\u_core/u_regs/_303_ ),
    .Z(\u_core/u_regs/_056_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_626_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/regs[7] [3]),
    .S(\u_core/u_regs/_303_ ),
    .Z(\u_core/u_regs/_057_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_627_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/regs[7] [2]),
    .S(\u_core/u_regs/_303_ ),
    .Z(\u_core/u_regs/_058_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_628_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/regs[7] [1]),
    .S(\u_core/u_regs/_303_ ),
    .Z(\u_core/u_regs/_059_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_629_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/regs[7] [0]),
    .S(\u_core/u_regs/_303_ ),
    .Z(\u_core/u_regs/_060_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_630_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_290_ ),
    .A3(\u_core/u_regs/_181_ ),
    .ZN(\u_core/u_regs/_304_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_631_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/regs[8] [6]),
    .S(\u_core/u_regs/_304_ ),
    .Z(\u_core/u_regs/_061_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_632_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/regs[8] [5]),
    .S(\u_core/u_regs/_304_ ),
    .Z(\u_core/u_regs/_062_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_633_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/regs[8] [4]),
    .S(\u_core/u_regs/_304_ ),
    .Z(\u_core/u_regs/_063_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_634_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/regs[8] [3]),
    .S(\u_core/u_regs/_304_ ),
    .Z(\u_core/u_regs/_064_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_635_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/regs[8] [2]),
    .S(\u_core/u_regs/_304_ ),
    .Z(\u_core/u_regs/_065_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_636_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/regs[8] [1]),
    .S(\u_core/u_regs/_304_ ),
    .Z(\u_core/u_regs/_066_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_637_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/regs[8] [0]),
    .S(\u_core/u_regs/_304_ ),
    .Z(\u_core/u_regs/_067_ ));
 gf180mcu_fd_sc_mcu9t5v0__and3_1 \u_core/u_regs/_638_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_293_ ),
    .A3(\u_core/u_regs/_181_ ),
    .Z(\u_core/u_regs/_305_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_640_  (.I0(\u_core/u_regs/regs[9] [6]),
    .I1(\u_core/_009_ ),
    .S(\u_core/u_regs/_305_ ),
    .Z(\u_core/u_regs/_068_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_641_  (.I0(\u_core/u_regs/regs[9] [5]),
    .I1(\u_core/_008_ ),
    .S(\u_core/u_regs/_305_ ),
    .Z(\u_core/u_regs/_069_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_642_  (.I0(\u_core/u_regs/regs[9] [4]),
    .I1(\u_core/_007_ ),
    .S(\u_core/u_regs/_305_ ),
    .Z(\u_core/u_regs/_070_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_643_  (.I0(\u_core/u_regs/regs[9] [3]),
    .I1(\u_core/_006_ ),
    .S(\u_core/u_regs/_305_ ),
    .Z(\u_core/u_regs/_071_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_644_  (.I0(\u_core/u_regs/regs[9] [2]),
    .I1(\u_core/_005_ ),
    .S(\u_core/u_regs/_305_ ),
    .Z(\u_core/u_regs/_072_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_645_  (.I0(\u_core/u_regs/regs[9] [1]),
    .I1(\u_core/_004_ ),
    .S(\u_core/u_regs/_305_ ),
    .Z(\u_core/u_regs/_073_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_646_  (.I0(\u_core/u_regs/regs[9] [0]),
    .I1(\u_core/_003_ ),
    .S(\u_core/u_regs/_305_ ),
    .Z(\u_core/u_regs/_074_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand2_1 \u_core/u_regs/_647_  (.A1(\u_core/pointer_write ),
    .A2(\u_core/u_regs/_141_ ),
    .ZN(\u_core/u_regs/_307_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_649_  (.I0(\u_core/pointer_next [6]),
    .I1(\u_core/u_regs/regs[10] [6]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_309_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_650_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_295_ ),
    .A3(\u_core/u_regs/_181_ ),
    .ZN(\u_core/u_regs/_310_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_651_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/_309_ ),
    .S(\u_core/u_regs/_310_ ),
    .Z(\u_core/u_regs/_075_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_652_  (.I0(\u_core/pointer_next [5]),
    .I1(\u_core/u_regs/regs[10] [5]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_311_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_653_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/_311_ ),
    .S(\u_core/u_regs/_310_ ),
    .Z(\u_core/u_regs/_076_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_654_  (.I0(\u_core/pointer_next [4]),
    .I1(\u_core/u_regs/regs[10] [4]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_312_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_655_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/_312_ ),
    .S(\u_core/u_regs/_310_ ),
    .Z(\u_core/u_regs/_077_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_656_  (.I0(\u_core/pointer_next [3]),
    .I1(\u_core/u_regs/regs[10] [3]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_313_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_657_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/_313_ ),
    .S(\u_core/u_regs/_310_ ),
    .Z(\u_core/u_regs/_078_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_658_  (.I0(\u_core/pointer_next [2]),
    .I1(\u_core/u_regs/regs[10] [2]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_314_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_659_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/_314_ ),
    .S(\u_core/u_regs/_310_ ),
    .Z(\u_core/u_regs/_079_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_660_  (.I0(\u_core/pointer_next [1]),
    .I1(\u_core/u_regs/regs[10] [1]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_315_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_661_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/_315_ ),
    .S(\u_core/u_regs/_310_ ),
    .Z(\u_core/u_regs/_080_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_662_  (.I0(\u_core/pointer_next [0]),
    .I1(\u_core/u_regs/regs[10] [0]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_316_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_663_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/_316_ ),
    .S(\u_core/u_regs/_310_ ),
    .Z(\u_core/u_regs/_081_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_664_  (.I0(\u_core/pointer_next [14]),
    .I1(\u_core/u_regs/regs[11] [6]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_317_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_665_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_279_ ),
    .A3(\u_core/u_regs/_181_ ),
    .ZN(\u_core/u_regs/_318_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_666_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/_317_ ),
    .S(\u_core/u_regs/_318_ ),
    .Z(\u_core/u_regs/_082_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_667_  (.I0(\u_core/pointer_next [13]),
    .I1(\u_core/u_regs/regs[11] [5]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_319_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_668_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/_319_ ),
    .S(\u_core/u_regs/_318_ ),
    .Z(\u_core/u_regs/_083_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_669_  (.I0(\u_core/pointer_next [12]),
    .I1(\u_core/u_regs/regs[11] [4]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_320_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_670_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/_320_ ),
    .S(\u_core/u_regs/_318_ ),
    .Z(\u_core/u_regs/_084_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_671_  (.I0(\u_core/pointer_next [11]),
    .I1(\u_core/u_regs/regs[11] [3]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_321_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_672_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/_321_ ),
    .S(\u_core/u_regs/_318_ ),
    .Z(\u_core/u_regs/_085_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_673_  (.I0(\u_core/pointer_next [10]),
    .I1(\u_core/u_regs/regs[11] [2]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_322_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_674_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/_322_ ),
    .S(\u_core/u_regs/_318_ ),
    .Z(\u_core/u_regs/_086_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_675_  (.I0(\u_core/pointer_next [9]),
    .I1(\u_core/u_regs/regs[11] [1]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_323_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_676_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/_323_ ),
    .S(\u_core/u_regs/_318_ ),
    .Z(\u_core/u_regs/_087_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_677_  (.I0(\u_core/pointer_next [8]),
    .I1(\u_core/u_regs/regs[11] [0]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_324_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_678_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/_324_ ),
    .S(\u_core/u_regs/_318_ ),
    .Z(\u_core/u_regs/_088_ ));
 gf180mcu_fd_sc_mcu9t5v0__clkinv_1 \u_core/u_regs/_679_  (.I(\u_core/net186 ),
    .ZN(\u_core/u_regs/_325_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_680_  (.A1(\u_core/u_regs/_325_ ),
    .A2(\u_core/net187 ),
    .A3(\u_core/pointer_write ),
    .ZN(\u_core/u_regs/_326_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_682_  (.I0(\u_core/pointer_next [6]),
    .I1(\u_core/u_regs/regs[12] [6]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_328_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_683_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_175_ ),
    .A3(\u_core/u_regs/_290_ ),
    .ZN(\u_core/u_regs/_329_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_684_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/_328_ ),
    .S(\u_core/u_regs/_329_ ),
    .Z(\u_core/u_regs/_089_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_685_  (.I0(\u_core/pointer_next [5]),
    .I1(\u_core/u_regs/regs[12] [5]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_330_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_686_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/_330_ ),
    .S(\u_core/u_regs/_329_ ),
    .Z(\u_core/u_regs/_090_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_687_  (.I0(\u_core/pointer_next [4]),
    .I1(\u_core/u_regs/regs[12] [4]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_331_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_688_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/_331_ ),
    .S(\u_core/u_regs/_329_ ),
    .Z(\u_core/u_regs/_091_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_689_  (.I0(\u_core/pointer_next [3]),
    .I1(\u_core/u_regs/regs[12] [3]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_332_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_690_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/_332_ ),
    .S(\u_core/u_regs/_329_ ),
    .Z(\u_core/u_regs/_092_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_691_  (.I0(\u_core/pointer_next [2]),
    .I1(\u_core/u_regs/regs[12] [2]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_333_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_692_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/_333_ ),
    .S(\u_core/u_regs/_329_ ),
    .Z(\u_core/u_regs/_093_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_693_  (.I0(\u_core/pointer_next [1]),
    .I1(\u_core/u_regs/regs[12] [1]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_334_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_694_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/_334_ ),
    .S(\u_core/u_regs/_329_ ),
    .Z(\u_core/u_regs/_094_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_695_  (.I0(\u_core/pointer_next [0]),
    .I1(\u_core/u_regs/regs[12] [0]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_335_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_696_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/_335_ ),
    .S(\u_core/u_regs/_329_ ),
    .Z(\u_core/u_regs/_095_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_697_  (.I0(\u_core/pointer_next [14]),
    .I1(\u_core/u_regs/regs[13] [6]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_336_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_698_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_175_ ),
    .A3(\u_core/u_regs/_293_ ),
    .ZN(\u_core/u_regs/_337_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_699_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/_336_ ),
    .S(\u_core/u_regs/_337_ ),
    .Z(\u_core/u_regs/_096_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_700_  (.I0(\u_core/pointer_next [13]),
    .I1(\u_core/u_regs/regs[13] [5]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_338_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_701_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/_338_ ),
    .S(\u_core/u_regs/_337_ ),
    .Z(\u_core/u_regs/_097_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_702_  (.I0(\u_core/pointer_next [12]),
    .I1(\u_core/u_regs/regs[13] [4]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_339_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_703_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/_339_ ),
    .S(\u_core/u_regs/_337_ ),
    .Z(\u_core/u_regs/_098_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_704_  (.I0(\u_core/pointer_next [11]),
    .I1(\u_core/u_regs/regs[13] [3]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_340_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_705_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/_340_ ),
    .S(\u_core/u_regs/_337_ ),
    .Z(\u_core/u_regs/_099_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_706_  (.I0(\u_core/pointer_next [10]),
    .I1(\u_core/u_regs/regs[13] [2]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_341_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_707_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/_341_ ),
    .S(\u_core/u_regs/_337_ ),
    .Z(\u_core/u_regs/_100_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_708_  (.I0(\u_core/pointer_next [9]),
    .I1(\u_core/u_regs/regs[13] [1]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_342_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_709_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/_342_ ),
    .S(\u_core/u_regs/_337_ ),
    .Z(\u_core/u_regs/_101_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_710_  (.I0(\u_core/pointer_next [8]),
    .I1(\u_core/u_regs/regs[13] [0]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_343_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_711_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/_343_ ),
    .S(\u_core/u_regs/_337_ ),
    .Z(\u_core/u_regs/_102_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_712_  (.I0(\u_core/pointer_next [6]),
    .I1(\u_core/z [6]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_344_ ));
 gf180mcu_fd_sc_mcu9t5v0__nand3_1 \u_core/u_regs/_713_  (.A1(\u_core/_002_ ),
    .A2(\u_core/u_regs/_175_ ),
    .A3(\u_core/u_regs/_295_ ),
    .ZN(\u_core/u_regs/_345_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_714_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/_344_ ),
    .S(\u_core/u_regs/_345_ ),
    .Z(\u_core/u_regs/_103_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_715_  (.I0(\u_core/pointer_next [5]),
    .I1(\u_core/z [5]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_346_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_716_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/_346_ ),
    .S(\u_core/u_regs/_345_ ),
    .Z(\u_core/u_regs/_104_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_717_  (.I0(\u_core/pointer_next [4]),
    .I1(\u_core/z [4]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_347_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_718_  (.I0(\u_core/_007_ ),
    .I1(\u_core/u_regs/_347_ ),
    .S(\u_core/u_regs/_345_ ),
    .Z(\u_core/u_regs/_105_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_719_  (.I0(\u_core/pointer_next [3]),
    .I1(\u_core/z [3]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_348_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_720_  (.I0(\u_core/_006_ ),
    .I1(\u_core/u_regs/_348_ ),
    .S(\u_core/u_regs/_345_ ),
    .Z(\u_core/u_regs/_106_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_722_  (.I0(\u_core/pointer_next [15]),
    .I1(\u_core/u_regs/regs[15] [7]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_350_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_723_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/_350_ ),
    .S(\u_core/u_regs/_280_ ),
    .Z(\u_core/u_regs/_107_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_724_  (.I0(\u_core/pointer_next [7]),
    .I1(\u_core/z [7]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_351_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_725_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/_351_ ),
    .S(\u_core/u_regs/_345_ ),
    .Z(\u_core/u_regs/_108_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_726_  (.I0(\u_core/pointer_next [15]),
    .I1(\u_core/u_regs/regs[13] [7]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_352_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_727_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/_352_ ),
    .S(\u_core/u_regs/_337_ ),
    .Z(\u_core/u_regs/_109_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_728_  (.I0(\u_core/pointer_next [7]),
    .I1(\u_core/u_regs/regs[12] [7]),
    .S(\u_core/u_regs/_326_ ),
    .Z(\u_core/u_regs/_353_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_729_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/_353_ ),
    .S(\u_core/u_regs/_329_ ),
    .Z(\u_core/u_regs/_110_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_730_  (.I0(\u_core/pointer_next [15]),
    .I1(\u_core/u_regs/regs[11] [7]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_354_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_731_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/_354_ ),
    .S(\u_core/u_regs/_318_ ),
    .Z(\u_core/u_regs/_111_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_732_  (.I0(\u_core/pointer_next [7]),
    .I1(\u_core/u_regs/regs[10] [7]),
    .S(\u_core/u_regs/_307_ ),
    .Z(\u_core/u_regs/_355_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_733_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/_355_ ),
    .S(\u_core/u_regs/_310_ ),
    .Z(\u_core/u_regs/_112_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_734_  (.I0(\u_core/u_regs/regs[9] [7]),
    .I1(\u_core/_010_ ),
    .S(\u_core/u_regs/_305_ ),
    .Z(\u_core/u_regs/_113_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_735_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/regs[8] [7]),
    .S(\u_core/u_regs/_304_ ),
    .Z(\u_core/u_regs/_114_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_736_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/regs[7] [7]),
    .S(\u_core/u_regs/_303_ ),
    .Z(\u_core/u_regs/_115_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_737_  (.I0(\u_core/u_regs/regs[6] [7]),
    .I1(\u_core/_010_ ),
    .S(\u_core/u_regs/_301_ ),
    .Z(\u_core/u_regs/_116_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_738_  (.I0(\u_core/u_regs/regs[5] [7]),
    .I1(\u_core/_010_ ),
    .S(\u_core/u_regs/_299_ ),
    .Z(\u_core/u_regs/_117_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_739_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/regs[4] [7]),
    .S(\u_core/u_regs/_298_ ),
    .Z(\u_core/u_regs/_118_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_740_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/regs[3] [7]),
    .S(\u_core/u_regs/_297_ ),
    .Z(\u_core/u_regs/_119_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_741_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/regs[2] [7]),
    .S(\u_core/u_regs/_296_ ),
    .Z(\u_core/u_regs/_120_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_742_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/regs[1] [7]),
    .S(\u_core/u_regs/_294_ ),
    .Z(\u_core/u_regs/_121_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_743_  (.I0(\u_core/_010_ ),
    .I1(\u_core/u_regs/regs[0] [7]),
    .S(\u_core/u_regs/_291_ ),
    .Z(\u_core/u_regs/_122_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_744_  (.I0(\u_core/pointer_next [2]),
    .I1(\u_core/z [2]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_356_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_745_  (.I0(\u_core/_005_ ),
    .I1(\u_core/u_regs/_356_ ),
    .S(\u_core/u_regs/_345_ ),
    .Z(\u_core/u_regs/_123_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_746_  (.I0(\u_core/pointer_next [1]),
    .I1(\u_core/z [1]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_357_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_747_  (.I0(\u_core/_004_ ),
    .I1(\u_core/u_regs/_357_ ),
    .S(\u_core/u_regs/_345_ ),
    .Z(\u_core/u_regs/_124_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_748_  (.I0(\u_core/pointer_next [0]),
    .I1(\u_core/z [0]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_358_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_749_  (.I0(\u_core/_003_ ),
    .I1(\u_core/u_regs/_358_ ),
    .S(\u_core/u_regs/_345_ ),
    .Z(\u_core/u_regs/_125_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_750_  (.I0(\u_core/pointer_next [14]),
    .I1(\u_core/u_regs/regs[15] [6]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_359_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_751_  (.I0(\u_core/_009_ ),
    .I1(\u_core/u_regs/_359_ ),
    .S(\u_core/u_regs/_280_ ),
    .Z(\u_core/u_regs/_126_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_752_  (.I0(\u_core/pointer_next [13]),
    .I1(\u_core/u_regs/regs[15] [5]),
    .S(\u_core/u_regs/_273_ ),
    .Z(\u_core/u_regs/_360_ ));
 gf180mcu_fd_sc_mcu9t5v0__mux2_1 \u_core/u_regs/_753_  (.I0(\u_core/_008_ ),
    .I1(\u_core/u_regs/_360_ ),
    .S(\u_core/u_regs/_280_ ),
    .Z(\u_core/u_regs/_127_ ));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_754_  (.D(\u_core/u_regs/_004_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/z [8]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_755_  (.D(\u_core/u_regs/_003_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_regs/regs[15] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_756_  (.D(\u_core/u_regs/_002_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[15] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_757_  (.D(\u_core/u_regs/_001_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[15] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_758_  (.D(\u_core/u_regs/_000_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[15] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_759_  (.D(\u_core/u_regs/_127_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[15] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_760_  (.D(\u_core/u_regs/_126_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[15] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_761_  (.D(\u_core/u_regs/_107_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[15] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_762_  (.D(\u_core/u_regs/_125_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/z [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_763_  (.D(\u_core/u_regs/_124_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/z [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_764_  (.D(\u_core/u_regs/_123_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/z [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_765_  (.D(\u_core/u_regs/_106_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/z [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_766_  (.D(\u_core/u_regs/_105_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/z [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_767_  (.D(\u_core/u_regs/_104_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/z [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_768_  (.D(\u_core/u_regs/_103_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/z [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_769_  (.D(\u_core/u_regs/_108_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/z [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_770_  (.D(\u_core/u_regs/_102_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_regs/regs[13] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_771_  (.D(\u_core/u_regs/_101_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[13] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_772_  (.D(\u_core/u_regs/_100_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[13] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_773_  (.D(\u_core/u_regs/_099_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[13] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_774_  (.D(\u_core/u_regs/_098_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[13] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_775_  (.D(\u_core/u_regs/_097_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[13] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_776_  (.D(\u_core/u_regs/_096_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[13] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_777_  (.D(\u_core/u_regs/_109_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[13] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_778_  (.D(\u_core/u_regs/_095_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_regs/regs[12] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_779_  (.D(\u_core/u_regs/_094_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[12] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_780_  (.D(\u_core/u_regs/_093_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_regs/regs[12] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_781_  (.D(\u_core/u_regs/_092_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[12] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_782_  (.D(\u_core/u_regs/_091_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[12] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_783_  (.D(\u_core/u_regs/_090_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[12] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_784_  (.D(\u_core/u_regs/_089_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[12] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_785_  (.D(\u_core/u_regs/_110_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[12] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_786_  (.D(\u_core/u_regs/_088_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_regs/regs[11] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_787_  (.D(\u_core/u_regs/_087_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[11] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_788_  (.D(\u_core/u_regs/_086_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[11] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_789_  (.D(\u_core/u_regs/_085_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[11] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_790_  (.D(\u_core/u_regs/_084_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[11] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_791_  (.D(\u_core/u_regs/_083_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[11] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_792_  (.D(\u_core/u_regs/_082_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[11] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_793_  (.D(\u_core/u_regs/_111_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[11] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_794_  (.D(\u_core/u_regs/_081_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[10] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_795_  (.D(\u_core/u_regs/_080_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[10] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_796_  (.D(\u_core/u_regs/_079_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[10] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_797_  (.D(\u_core/u_regs/_078_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[10] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_798_  (.D(\u_core/u_regs/_077_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_regs/regs[10] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_799_  (.D(\u_core/u_regs/_076_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[10] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_800_  (.D(\u_core/u_regs/_075_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[10] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_801_  (.D(\u_core/u_regs/_112_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[10] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_802_  (.D(\u_core/u_regs/_074_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[9] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_803_  (.D(\u_core/u_regs/_073_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[9] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_804_  (.D(\u_core/u_regs/_072_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[9] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_805_  (.D(\u_core/u_regs/_071_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[9] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_806_  (.D(\u_core/u_regs/_070_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[9] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_807_  (.D(\u_core/u_regs/_069_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[9] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_808_  (.D(\u_core/u_regs/_068_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[9] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_809_  (.D(\u_core/u_regs/_113_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[9] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_810_  (.D(\u_core/u_regs/_067_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[8] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_811_  (.D(\u_core/u_regs/_066_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[8] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_812_  (.D(\u_core/u_regs/_065_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[8] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_813_  (.D(\u_core/u_regs/_064_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[8] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_814_  (.D(\u_core/u_regs/_063_ ),
    .CLK(clknet_leaf_25_clk_regs),
    .Q(\u_core/u_regs/regs[8] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_815_  (.D(\u_core/u_regs/_062_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[8] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_816_  (.D(\u_core/u_regs/_061_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[8] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_817_  (.D(\u_core/u_regs/_114_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[8] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_818_  (.D(\u_core/u_regs/_060_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[7] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_819_  (.D(\u_core/u_regs/_059_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[7] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_820_  (.D(\u_core/u_regs/_058_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[7] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_821_  (.D(\u_core/u_regs/_057_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[7] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_822_  (.D(\u_core/u_regs/_056_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[7] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_823_  (.D(\u_core/u_regs/_055_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[7] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_824_  (.D(\u_core/u_regs/_054_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[7] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_825_  (.D(\u_core/u_regs/_115_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[7] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_826_  (.D(\u_core/u_regs/_053_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[6] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_827_  (.D(\u_core/u_regs/_052_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[6] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_828_  (.D(\u_core/u_regs/_051_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[6] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_829_  (.D(\u_core/u_regs/_050_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[6] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_830_  (.D(\u_core/u_regs/_049_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[6] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_831_  (.D(\u_core/u_regs/_048_ ),
    .CLK(clknet_leaf_2_clk_regs),
    .Q(\u_core/u_regs/regs[6] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_832_  (.D(\u_core/u_regs/_047_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[6] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_833_  (.D(\u_core/u_regs/_116_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[6] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_834_  (.D(\u_core/u_regs/_046_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[5] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_835_  (.D(\u_core/u_regs/_045_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[5] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_836_  (.D(\u_core/u_regs/_044_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[5] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_837_  (.D(\u_core/u_regs/_043_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[5] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_838_  (.D(\u_core/u_regs/_042_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[5] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_839_  (.D(\u_core/u_regs/_041_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[5] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_840_  (.D(\u_core/u_regs/_040_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[5] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_841_  (.D(\u_core/u_regs/_117_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[5] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_842_  (.D(\u_core/u_regs/_039_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[4] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_843_  (.D(\u_core/u_regs/_038_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[4] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_844_  (.D(\u_core/u_regs/_037_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[4] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_845_  (.D(\u_core/u_regs/_036_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[4] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_846_  (.D(\u_core/u_regs/_035_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[4] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_847_  (.D(\u_core/u_regs/_034_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[4] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_848_  (.D(\u_core/u_regs/_033_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[4] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_849_  (.D(\u_core/u_regs/_118_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[4] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_850_  (.D(\u_core/u_regs/_032_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[3] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_851_  (.D(\u_core/u_regs/_031_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[3] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_852_  (.D(\u_core/u_regs/_030_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[3] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_853_  (.D(\u_core/u_regs/_029_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[3] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_854_  (.D(\u_core/u_regs/_028_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[3] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_855_  (.D(\u_core/u_regs/_027_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[3] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_856_  (.D(\u_core/u_regs/_026_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[3] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_857_  (.D(\u_core/u_regs/_119_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[3] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_858_  (.D(\u_core/u_regs/_025_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[2] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_859_  (.D(\u_core/u_regs/_024_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[2] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_860_  (.D(\u_core/u_regs/_023_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[2] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_861_  (.D(\u_core/u_regs/_022_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[2] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_862_  (.D(\u_core/u_regs/_021_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[2] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_863_  (.D(\u_core/u_regs/_020_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[2] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_864_  (.D(\u_core/u_regs/_019_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[2] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_865_  (.D(\u_core/u_regs/_120_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[2] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_866_  (.D(\u_core/u_regs/_018_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[1] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_867_  (.D(\u_core/u_regs/_017_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[1] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_868_  (.D(\u_core/u_regs/_016_ ),
    .CLK(clknet_leaf_4_clk_regs),
    .Q(\u_core/u_regs/regs[1] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_869_  (.D(\u_core/u_regs/_015_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[1] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_870_  (.D(\u_core/u_regs/_014_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[1] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_871_  (.D(\u_core/u_regs/_013_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[1] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_872_  (.D(\u_core/u_regs/_012_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[1] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_873_  (.D(\u_core/u_regs/_121_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[1] [7]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_874_  (.D(\u_core/u_regs/_011_ ),
    .CLK(clknet_leaf_0_clk_regs),
    .Q(\u_core/u_regs/regs[0] [0]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_875_  (.D(\u_core/u_regs/_010_ ),
    .CLK(clknet_leaf_5_clk_regs),
    .Q(\u_core/u_regs/regs[0] [1]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_876_  (.D(\u_core/u_regs/_009_ ),
    .CLK(clknet_leaf_26_clk_regs),
    .Q(\u_core/u_regs/regs[0] [2]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_877_  (.D(\u_core/u_regs/_008_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[0] [3]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_878_  (.D(\u_core/u_regs/_007_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[0] [4]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_879_  (.D(\u_core/u_regs/_006_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[0] [5]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_880_  (.D(\u_core/u_regs/_005_ ),
    .CLK(clknet_leaf_1_clk_regs),
    .Q(\u_core/u_regs/regs[0] [6]));
 gf180mcu_fd_sc_mcu9t5v0__dffq_1 \u_core/u_regs/_881_  (.D(\u_core/u_regs/_122_ ),
    .CLK(clknet_leaf_3_clk_regs),
    .Q(\u_core/u_regs/regs[0] [7]));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_regs/place181  (.I(\u_core/u_regs/_144_ ),
    .Z(\u_core/u_regs/net181 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_regs/place182  (.I(\u_core/load_num [0]),
    .Z(\u_core/u_regs/net182 ));
 gf180mcu_fd_sc_mcu9t5v0__buf_4 \u_core/u_regs/place183  (.I(\u_core/load_num [1]),
    .Z(\u_core/u_regs/net183 ));
 assign io_addr_0 = io_addr_0143;
 assign io_addr_1 = io_addr_1150;
 assign io_addr_2 = io_addr_2151;
 assign io_addr_4 = io_addr_4152;
endmodule
