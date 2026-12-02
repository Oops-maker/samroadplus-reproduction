# SAM-Road++ 实验归档

本次快照保留了 City-scale 实验结束后、准备 Global-Scale 训练时的工作区状态。当前 `config/toponet_vitb_512_cityscale.yaml` 的数据集字段是 `globalscale`。复查已完成的 City-scale 推理时，请使用该次运行保存的配置。

[City-scale 推理配置](save/cityscale_ks5opwlx_epoch9_20261202_022913/config.yaml) · [APLS](save/cityscale_ks5opwlx_epoch9_20261202_022913/score/apls.json) · [TOPO](save/cityscale_ks5opwlx_epoch9_20261202_022913/score/topo.json)

City-scale 运行使用 checkpoint `epoch=9-step=1440.ckpt`，共计分 27 张测试图。工作区通过 `sam/segment_anything` 和 `cityscale_metric` 引用相邻 Highcold-Benchmark 工作区中的 SAM 实现和评测器。数据集、生成的掩膜、权重、逐图预测、训练日志及 W&B 文件保存在实验机器上。
